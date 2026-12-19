# Project Direction

Status: exploratory reset

## The current insight

This project is not primarily a church administration system or an AI chatbot.

The deeper idea is a personal memory system for the people around me. I am
forgetful, and I want to remember useful, human details about people I meet:
what matters to them, what we talked about, what I should follow up on, and
what would help me be more present in the next conversation.

One possible framing is a **reverse API**: instead of exposing my own data and
capabilities to software, I create a structured interface for remembering the
people and relationships around me.

Working description:

> A private, API-first relationship memory system that helps me capture and
> retrieve useful context about the people I know.

## Direct product goal

I want to remember information about the people who matter to me, because I
often forget details such as birthdays, favorite things, important events, and
what we talked about.

When I ask a question later, the system should retrieve the relevant memory and
give me a useful answer.

Examples:

- “When is Ana’s birthday?”
- “What does Miguel like?”
- “What were we talking about the last time I saw Lea?”
- “What should I remember before I meet Carlo again?”

The first measure of success is not how advanced the technology is. It is
whether I can ask about someone I care about and receive the information I
previously chose to remember.

The core loop is:

```text
Remember something → store it → ask later → retrieve a useful answer
```

If the system cannot reliably answer the questions I actually ask, it is not
yet solving the problem.

## Scope boundary

### Initial scope: people memory

The first version is for remembering people who matter to me:

- birthdays and important dates;
- favorite things and personal details;
- family, work, interests, and life context;
- previous conversations;
- follow-ups connected to a person.

### Future scope: personal planning

At some point, I may also want the system to help monitor my planner, plans,
goals, and calendar—for example, planning for 2027. That is a separate scope
and should not expand the first version prematurely.

The only bridge in the first version is a simple person-related follow-up, such
as “ask Ana about her new job.” A full planner should come later with its own
model for plans, tasks, dates, recurring items, and calendar integration.

## What this is not yet

- Not an AI product yet.
- Not a church CRM or staff administration platform.
- Not an attendance, tithes, or pledges tracker.
- Not a system for profiling or surveilling people.
- Not a large social network or shared database.

AI may become useful later for search, summaries, or reminders, but it should
not define the first version. The first version should prove that structured
memory is useful on its own.

## Likely initial user

The first user is me.

Starting as a personal tool keeps the product focused and makes privacy,
workflow, and usefulness easier to understand before considering team or
multi-user features.

## Core jobs to be done

1. After meeting someone, quickly record useful context.
2. Before seeing someone again, review a concise memory brief.
3. Search for something I remember vaguely.
4. Record and remember follow-ups.
5. Correct, update, or delete memories easily.

## Possible core resources

The API should start with a small, understandable model:

- **Person** — name, contact details, relationship, tags, and privacy status.
- **Interaction** — when and where we met, what we discussed, and notes.
- **Memory** — a useful fact or preference connected to a person.
- **Follow-up** — something I want to remember to do or ask.

The model should preserve dates and sources where possible. A memory should be
editable and deletable rather than treated as permanently true.

## API-first direction

The API is the product foundation. A web or mobile interface should be a client
of the API, not the place where the domain model is invented accidentally.

The first API should make it possible to:

- create and update people;
- record interactions;
- attach memories and follow-ups to people;
- retrieve a person timeline;
- search people, interactions, and memories;
- request a simple pre-conversation brief;
- export and delete my data.

The first client can be deliberately plain. Speed of capture and quality of
retrieval matter more than visual polish.

## Questions to answer before building much more

### Purpose

- What kinds of details are genuinely useful for me to remember?
- What have I wished I could remember before a conversation?
- Is the main value remembering facts, conversations, follow-ups, or all three?

### Capture

- Will I record notes immediately after meeting someone?
- What is the smallest useful note I can enter in under a minute?
- Should capture be typed, dictated, or both?

### Retrieval

- Do I prefer a person page, a timeline, search, or a pre-meeting brief?
- What should appear first when I open a person?
- How should uncertain or outdated memories be shown?

### Boundaries and privacy

- What information should never be stored?
- Should a person be able to ask me to delete or correct something?
- How will the data be protected and backed up?
- Is this strictly personal, or could it eventually support trusted collaborators?

### Naming

“Reverse API” is an interesting concept and could be the internal project idea,
but it may be too technical as a product name. “Staff Memory” is also probably
too narrow if the system is about all the people in my life.

Possible working names can remain open for now. Naming should follow a clearer
understanding of the product rather than drive the product prematurely.

## Smallest useful experiment

Before changing frameworks or adding AI, build one vertical slice:

1. Create a person.
2. Add one interaction note.
3. Add one memory and one follow-up.
4. Open the person and see a useful timeline.
5. Search for that person or memory through the API.

If using this repeatedly feels valuable, continue. If it feels like data entry
without a meaningful retrieval moment, revise or stop without treating that as
failure.

## Current technology stance

Do not rewrite the project solely because the old implementation is incomplete.
The technology decision should serve the experiment:

- keep the API and domain model small;
- postpone AI;
- postpone native mobile apps;
- avoid administrative features that do not serve personal memory;
- choose a database and framework only after the core model is clear.

## Minimal storage and search plan

The words **Supabase**, **pgvector**, and **RAG** describe different layers:

- **Supabase** can be the hosted Postgres database and API foundation.
- **pgvector** is a Postgres extension for storing and searching embeddings.
- **RAG** is an AI retrieval pattern: retrieve relevant data, then give it to
  a language model to generate an answer.

For this project, start with only Supabase/Postgres and ordinary database
queries. The first version does not need embeddings, pgvector, or RAG. A small
personal memory system can use regular tables and simple search first.

Suggested minimal stack:

- React client, kept thin;
- Supabase Postgres for `people`, `interactions`, `memories`, and `follow_ups`;
- Supabase Auth only if login is needed;
- Supabase Storage only if we later add audio, photos, or attachments;
- no AI, embeddings, pgvector, or RAG in the first milestone.

Add complexity only when a real problem appears:

1. Add database indexes or full-text search when ordinary search becomes slow or
   inconvenient.
2. Add pgvector when keyword search cannot find memories by meaning, such as a
   search for “the person who was changing careers.”
3. Add RAG only when we want an AI-generated answer or conversation brief from
   the retrieved memories.

This gives us a simple progression:

```text
Postgres rows → better search → embeddings/pgvector → optional RAG
```

The data should remain useful and understandable even if every AI feature is
removed.

## RAG and pgvector considerations

Do not add either one just because the project is described as “AI.” Add them
only when the simpler system demonstrates a real limitation.

### Add pgvector when

- keyword or full-text search misses the meaning of a query;
- I want to find memories using related language rather than exact words;
- I want to discover similar or related memories.

Example: a note says that someone left their job and is exploring nursing,
while I search for “the person going through a career change.”

pgvector is a search layer for embeddings. It can remain inside Postgres with
the rest of the project data.

### Add RAG when

- I want to ask questions in natural language;
- I want generated summaries or pre-conversation briefs;
- manually reading a person’s timeline has become inconvenient.

Example: “I’m meeting Maria tomorrow. What should I remember, and what
follow-up is pending?” The system would retrieve Maria’s relevant memories and
give them to an AI model to produce a concise answer.

RAG should come after the data model and retrieval behavior are trustworthy.
Otherwise, it may produce a polished but incorrect summary.

### Decision order

```text
Postgres data
  → keyword/full-text search
  → pgvector if meaning-based search is needed
  → RAG if AI-generated answers are needed
```

For the first version, use neither. The project should remain useful as a
personal memory API even if all AI features are removed.

## Project compass: questions to revisit

These questions are meant to protect the purpose of the project and my energy.
They are not a checklist that must be answered all at once. Revisit the small
set that matches the current stage before adding a major feature.

### 1. Purpose

- Do I still want help remembering people, or has the problem changed?
- What kind of relationship or conversation do I want this to improve?
- If this project disappeared tomorrow, what would I genuinely miss?
- Am I building this because it matters to me, or because I feel obligated to
  finish it?

### 2. The user and the problem

- Am I still the first and primary user?
- What is one real situation where I currently forget something important?
- What would I want to know before meeting that person again?
- Is the problem frequent enough to justify using a tool?

### 3. The core behavior

- What is the smallest useful thing I can capture after a conversation?
- Can I record it in less than a minute?
- What is the moment when the stored information becomes useful again?
- Can I retrieve the answer faster than I could reconstruct it myself?

### 4. The deliverable

- What is the one promise of the first version?
- Can I describe the first version in one sentence?
- Does the next feature directly support capture, retrieval, or follow-up?
- If I remove this feature, does the core promise still work?
- Can I finish the next useful slice in one or two focused sessions?

### 5. Evidence of value

- Have I used the current version with real people or real memories?
- Did it help me remember something I would otherwise have forgotten?
- Did I return to it without forcing myself?
- What felt valuable, and what felt like tedious data entry?
- What is the smallest change that would make me want to use it again?

### 6. Scope and technology

- Am I solving the memory problem, or exploring technology for its own sake?
- Am I adding AI, RAG, pgvector, mobile, or a new framework before the basic
  workflow is proven?
- Can the current stack support the next experiment?
- What can I deliberately postpone?
- What can I delete from the old project without regret?

### 7. Trust and privacy

- Would I feel comfortable storing this information myself?
- Is this information necessary, or merely interesting?
- Can I correct, export, and delete a memory easily?
- Would I want the person involved to know this information is stored?
- What kinds of information should never be recorded?

### 8. Energy and sustainability

- Do I feel more curious after working on this, or mainly relieved when I stop?
- Is the current task small enough for my actual life right now?
- Am I making the project emotionally heavier than it needs to be?
- What would a gentle, sustainable pace look like?
- Would pausing be a healthy decision rather than a failure?

## Decision gates

### Continue

Continue when I use it repeatedly, it helps me remember something meaningful,
and the next improvement is clear and small.

### Simplify

Simplify when the idea matters but capture, setup, or maintenance feels too
heavy. Remove features before adding infrastructure.

### Change direction

Change direction when the underlying problem is real but the current workflow
does not help. Preserve the useful insight and replace the shape of the product.

### Pause or stop

Pause or stop when I no longer care about the problem, when using the project
does not improve my life, or when continuing is driven only by guilt. The work
already clarified what I learned; it does not need to become a product to have
been worthwhile.

## Default review rhythm

Before a coding session, answer only these three questions:

1. What real memory problem am I solving today?
2. What is the smallest useful change I can finish?
3. How will I know whether it helped?

After each small milestone, ask whether the project became more useful or only
more complicated. If it became more complicated without becoming more useful,
reduce scope before continuing.

