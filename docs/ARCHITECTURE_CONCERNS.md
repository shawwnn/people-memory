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

The new root repository will receive a remote named `origin` only after a new
root-level remote repository has been created. The old frontend and backend
`origin` remotes are not the origin for this new project.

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

