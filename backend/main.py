from typing import Literal

import httpx
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from postgrest.exceptions import APIError
from pydantic import BaseModel, Field

from ollama_service import generate_answer
from query_service import rewrite_question
from rag_service import build_context, retrieve_documents

app = FastAPI(title="EMSI Connect AI API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:3000",
        "http://127.0.0.1:3000",
    ],
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)


class ChatMessage(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=8000)


class ChatRequest(BaseModel):
    messages: list[ChatMessage] = Field(
        min_length=1,
        max_length=30,
    )


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/chat")
async def chat(request: ChatRequest):
    messages = [
        message.model_dump()
        for message in request.messages
    ]

    if messages[-1]["role"] != "user":
        raise HTTPException(
            status_code=400,
            detail="Le dernier message doit être une question utilisateur.",
        )

    question = messages[-1]["content"].strip()

    if not question:
        raise HTTPException(
            status_code=400,
            detail="La question est vide.",
        )

    try:
        if question.lower() == "@emsi":
            raise HTTPException(
                status_code=400,
                detail="Écris une question après @emsi.",
            )

        if question.lower().startswith("@emsi "):
            question = question[6:].strip()

            if not question:
                raise HTTPException(
                    status_code=400,
                    detail="Écris une question après @emsi.",
                )

            search_question = await rewrite_question(
                question,
                messages[:-1],
            )

            print("Messages reçus :", len(messages), flush=True)
            print("Question originale :", question, flush=True)
            print("Question reformulée :", search_question, flush=True)

            documents = await retrieve_documents(search_question)

            if not documents:
                return {
                    "answer": (
                        "Aucun passage pertinent trouvé dans la brochure EMSI."
                    )
                }

            context = build_context(documents)

            answer = await generate_answer(
                [{"role": "user", "content": search_question}],
                context=context,
            )

            pages = sorted({
                document["page_number"]
                for document in documents
            })

            pages_text = ", ".join(str(page) for page in pages)

            return {
                "answer": (
                    f"{answer}\n\n"
                    "Pages consultées (Brochure-EMSI.pdf) : "
                    f"{pages_text}"
                )
            }

        answer = await generate_answer(messages)
        return {"answer": answer}

    except httpx.TimeoutException as exc:
        raise HTTPException(
            status_code=504,
            detail="Temps de traitement dépassé.",
        ) from exc

    except httpx.ConnectError as exc:
        raise HTTPException(
            status_code=503,
            detail="Connexion à Ollama ou Supabase impossible.",
        ) from exc

    except APIError as exc:
        raise HTTPException(
            status_code=502,
            detail="Erreur de recherche dans Supabase.",
        ) from exc

    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502,
            detail="Erreur de communication avec un service externe.",
        ) from exc