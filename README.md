# People Memory

People Memory is a private, API-first system for helping one person remember
useful information about the people who matter to them.

It is designed for details such as birthdays, favorite things, life context,
previous conversations, follow-ups, and—when appropriate—church or ministry
context.

## The core promise

I should be able to record something useful about a person and ask for it later:

```text
Remember: Anna's birthday is June 12.

Ask: When is Anna's birthday?

Answer: Anna's birthday is June 12.
```

The first version should solve this through structured data and reliable API
lookups. It does not need AI to prove that the product is useful.

## Current direction

The project is being restarted as a small backend-first system:

1. Design the API and data model.
2. Build the backend/API.
3. Make the data model ready for future semantic search and RAG.
4. Validate the API with real memory examples.
5. Build a thin React + TypeScript client later.

Supabase Postgres is the chosen source of truth for new work. MongoDB is kept
only in the archived prototype. pgvector and RAG are future options, not MVP
requirements.

## Repository structure

```text
people-memory/
├── docs/                         # Project decisions and product direction
├── reference/legacy-prototype/   # Old prototype, kept for reference only
├── README.md                     # Human-facing project overview
└── .gitignore
```

The new `backend/` and `frontend/` directories will be created after the API
contract is finalized.

## MVP scope

The first useful version should support:

- creating a person;
- adding a structured memory;
- recording an interaction;
- adding a follow-up;
- asking a small set of supported questions;
- editing and deleting memories.

The planner, native mobile app, AI chatbot, RAG, pgvector, and church
administration dashboard are outside the first milestone.

## Documentation

- [Database schema](docs/DATABASE_SCHEMA.md)
- [API contract](docs/API_CONTRACT.md)
- [Project direction](docs/PROJECT_DIRECTION.md)
- [MVP profile questions](docs/MVP_PROFILE_QUESTIONS.md)
- [Architecture concerns and decisions](docs/ARCHITECTURE_CONCERNS.md)

## Current status

The initial Supabase migration and API contract are in place. The next
milestone is to validate the migration against a development Supabase project
and implement the structured question endpoint. The legacy prototype remains
archived for reference.
