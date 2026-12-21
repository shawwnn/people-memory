# API contract

## Transport

The initial CRUD interface is Supabase's generated Data API. Paths below are
relative to `https://<project-ref>.supabase.co/rest/v1`. Send the project
publishable key in `apikey` and a signed-in user's access token in
`Authorization: Bearer <token>`. Use JSON bodies with
`Content-Type: application/json`. Never use a service-role key in a client.

The paths are PostgREST table paths. The resource names and fields match the
[database schema](DATABASE_SCHEMA.md). The question endpoint described below is
a proposed custom endpoint and is not implemented by the migration.

## CRUD

| Resource | Create | List | Read, update, delete |
| --- | --- | --- | --- |
| People | `POST /people` | `GET /people` | `GET`, `PATCH`, `DELETE /people?id=eq.<id>` |
| Memories | `POST /memories` | `GET /memories?person_id=eq.<id>` | `GET`, `PATCH`, `DELETE /memories?id=eq.<id>` |
| Interactions | `POST /interactions` | `GET /interactions?person_id=eq.<id>` | `GET`, `PATCH`, `DELETE /interactions?id=eq.<id>` |
| Follow-ups | `POST /follow_ups` | `GET /follow_ups?person_id=eq.<id>` | `GET`, `PATCH`, `DELETE /follow_ups?id=eq.<id>` |

Use `Prefer: return=representation` to return changed rows on writes. List and
filtered read responses are arrays, including an empty array when no visible
rows match. Default write responses may have no body. Use `select` to limit
returned columns, `limit` and `offset` for paging, and `order` for stable
ordering, for example `order=occurred_at.desc,id.desc` for interactions.
Use `completed_at=is.null` to list open follow-ups. The server enforces
ownership through RLS. A missing or inaccessible row can both produce an empty
result. Treat non-2xx responses as errors and inspect the PostgREST error body
without logging sensitive payloads.

## Example capture

Create a person with `POST /people` and `Prefer: return=representation`.

```json
{"display_name":"Anna Rivera","context":"Met at a gardening group"}
```

Use the returned `id` as `<person-id>` in subsequent requests. Examples use
fictional data.

`POST /memories`

```json
{"person_id":"<person-id>","kind":"birthday","value":{"month":6,"day":12},"perspective":"volunteered"}
```

`POST /interactions`

```json
{"person_id":"<person-id>","occurred_at":"2026-06-10T15:00:00Z","kind":"call","summary":"Discussed the new garden."}
```

`POST /follow_ups`

```json
{"person_id":"<person-id>","interaction_id":"<interaction-id>","title":"Ask about the garden"}
```

An interaction ID is optional for memories and follow-ups. Change the birthday
with `PATCH /memories?id=eq.<memory-id>` and
`{"value":{"month":6,"day":13}}`. Delete it with
`DELETE /memories?id=eq.<memory-id>`. Mark a follow-up complete with
`PATCH /follow_ups?id=eq.<follow-up-id>` and a `completed_at` timestamp.
Deleting a person also deletes their associated records.

## Structured questions

The planned custom `POST /questions/answer` accepts a resolved person ID and
a supported question type. This keeps name ambiguity and natural-language
parsing outside the database contract. The endpoint must authenticate the
caller and query with their authorization context.

```json
{"person_id":"<person-id>","type":"birthday"}
```

A successful response contains the answer and source IDs.

```json
{"answer":"Anna Rivera's birthday is June 12.","memory_ids":["<memory-id>"],"interaction_ids":[],"follow_up_ids":[]}
```

Initial types are `birthday`, `favorites`, `last_interaction` and
`brief`. Birthday and favorites retrieve matching memory kinds. Last
interaction uses the newest `occurred_at`, with ID as a tie breaker. Brief
returns a concise deterministic summary of memories, recent interactions and
open follow-ups. Include source IDs for every item used. If there is no
matching information, return `answer: null` and empty source arrays. Unknown
types or malformed IDs return 400, missing authentication returns 401, and
an inaccessible or missing person returns 404. Multiple birthday records are
returned as conflicting candidates with their source IDs rather than silently
choosing one. This endpoint requires implementation and tests in the backend
milestone.

## Export and privacy

For an initial export, fetch all four tables using the authenticated user's
token, paging until exhausted. Preserve IDs and relationships. Treat the
result as private. Deleting a person removes their associated rows. Account
deletion requires a separate authenticated server-side workflow to delete the
Auth user; it is outside the generated CRUD interface.
