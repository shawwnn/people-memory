# Architecture Concerns and Decisions

Status: reset plan

This document records the concerns and decisions that shape the new project.
The goal is to prevent unnecessary rewrites and keep the first deliverable
small.

## Current project reset

The original prototype has been moved to:

```text
reference/legacy-prototype/
├── backend/     # Express + MongoDB/Mongoose prototype
└── frontend/    # React + JavaScript/Vite prototype
```

The legacy code is preserved as a reference. It is not the new product
direction, and new features should not be added there.

## Repository decision

The new project is a root-level Git repository with `main` as its initial
branch. This is the repository for the new API-first monorepo.

The legacy frontend and backend retain their own nested Git histories under
`reference/legacy-prototype/` and are ignored by the new root repository. This
keeps the reference code available locally without mixing its old commits into
the new product history.

The root repository preserves its existing history and uses
`https://github.com/shawwnn/people-memory.git` as its local `origin`. The hosted
repository and its history still need verification. The old frontend and backend
remotes are separate from the root origin.

## Priority order

The project should proceed in this order:

1. Design the API contract and core domain model.
2. Build the backend/API first.
3. Make the backend ready for future semantic search and RAG without adding
   either one to the first milestone.
4. Validate the API with real memory examples and automated tests.
5. Build a thin frontend later using React with TypeScript.

React with TypeScript is a planned client choice, not the first implementation
priority. The API and data model must remain usable without the frontend.

## Hard storage decision for new work

New work will use **Supabase Postgres** as the source of truth.

MongoDB remains only in the legacy prototype. We will not add new product
features to the old Mongo/Mongoose model, and we will not migrate that model
blindly. If any existing sample data becomes valuable, it can be imported into
the new schema later.

Reasons for this decision:

- the core data is relational: people, memories, interactions, and follow-ups;
- Supabase provides Postgres plus an API generated from the database schema;
- Row Level Security gives us a path toward protecting private relationship and
  church/ministry data;
- pgvector can be enabled later in the same Postgres database if semantic search
  proves useful;
- we avoid introducing a separate vector database before we need one.

Supabase's generated Data API is documented at:
https://supabase.com/docs/guides/api

Supabase's pgvector extension is documented at:
https://supabase.com/docs/guides/database/extensions/pgvector

## API-first design

The first API should model the problem rather than mirror the old member record.

Initial resources:

- `people`
- `memories`
- `interactions`
- `follow_ups`

Possible first operations:

```text
POST   /people
GET    /people
GET    /people/:id
POST   /people/:id/memories
GET    /people/:id/memories
PATCH  /memories/:id
DELETE /memories/:id
POST   /people/:id/interactions
POST   /people/:id/follow-ups
POST   /questions/answer
```

The CRUD operations can use Supabase's generated API where appropriate. A thin
custom backend endpoint can handle domain-specific question parsing and answer
formatting. We should not build a custom server that merely forwards every CRUD
request to Postgres.

## RAG-ready, without RAG now

The first version should answer exact, structured questions without AI:

```text
Question → recognized person and category → database lookup → answer
```

To remain RAG-ready, each memory should retain:

- the person it belongs to;
- a category or type, such as `birthday`, `favorite`, or `church_context`;
- a structured value where possible;
- the original note or source text;
- created and updated timestamps;
- optional interaction/source reference;
- correction and deletion support.

Later, if exact search cannot answer meaning-based queries, we can add an
embedding column and pgvector search. RAG should be added only when we want an
AI-generated summary or answer from retrieved memories.

The intended progression is:

```text
Structured lookup
  → keyword/full-text search
  → pgvector semantic search
  → optional RAG answer generation
```

No model provider, embedding pipeline, or vector index is required for the first
API milestone.

## Privacy and church/ministry data

Church and ministry context is an important category for this project, but it
may contain sensitive information. The design must include:

- private-by-default access;
- authentication before real personal data is stored;
- Row Level Security or equivalent authorization;
- easy correction, export, and deletion;
- no unnecessary health, trauma, financial, or spiritual-conflict details;
- a clear distinction between a person's volunteered information and my own
  interpretation.

## Public repository and private data

The root repository may be public. Public code is acceptable; public personal
data is not.

The repository may contain:

- source code;
- database migrations and schema definitions;
- API contracts;
- fictional or fully anonymized examples;
- documentation.

The repository must never contain:

- real people-memory records;
- church or pastoral notes;
- RAG source text or embeddings;
- Supabase secret keys;
- `.env` files or credentials;
- exported production data or database backups.

An API URL and a browser-safe Supabase publishable key may be visible in a
public client, but that does not make the data public. Every table containing
personal data must have Row Level Security enabled and policies must restrict
rows to the authenticated owner. Supabase documents that publishable keys only
reach data allowed by RLS, while secret keys bypass RLS and must remain on a
server or controlled backend. See the [Supabase API key guidance](https://supabase.com/docs/guides/getting-started/api-keys)
and [Row Level Security guidance](https://supabase.com/docs/guides/database/postgres/row-level-security).

RAG data is also private data. The original memory text and its embeddings must
be stored in protected Supabase tables, and vector retrieval must apply the
same authorization rules as ordinary memory retrieval. Supabase documents RLS
controls for pgvector-based RAG retrieval in [RAG with permissions](https://supabase.com/docs/guides/ai/rag-with-permissions).

If a future RAG feature sends retrieved text to an external model provider, that
provider boundary becomes another privacy decision. We must decide what data
may leave Supabase, which provider is trusted, and what retention policy applies
before enabling it.

Minimum security acceptance checks before storing real data:

1. An unauthenticated request cannot read personal rows.
2. An authenticated user cannot read another user's rows.
3. Secret keys exist only in server-side environment variables.
4. All seed and test data is fictional or anonymized.
5. Every memory, interaction, follow-up, and embedding can be corrected or
   deleted.

## Frontend consideration

The new client should eventually be React with TypeScript. It should remain a
thin client of the API and begin only after the backend can complete one useful
vertical slice:

1. Create a person.
2. Add a structured memory.
3. Ask a supported question.
4. Return the correct answer.
5. Edit or delete the memory.

## Current non-goals

- no native mobile application yet;
- no planner or 2027 planning module yet;
- no AI chatbot yet;
- no RAG yet;
- no pgvector yet;
- no church administration dashboard yet;
- no blind migration of the legacy MongoDB schema.

## Decision checkpoint

Before implementation begins, confirm these three points:

1. Supabase Postgres is the new source of truth.
2. The API models personal memories rather than the old church-member record.
3. The first success test is reliable structured question answering without AI.

