# Database schema

The migration in `supabase/migrations/20261221000000_people_memory.sql` defines
the initial Supabase schema. Apply it to a development project before using the
API. No hosted database has been changed by adding this file.

## Resources

| Table | Purpose | Key fields |
| --- | --- | --- |
| `people` | One person the owner remembers | `display_name`, optional `context`, `contact` JSON object |
| `interactions` | A conversation or other contact | `person_id`, `occurred_at`, `kind`, `summary` |
| `memories` | A fact or note about one person | `person_id`, `kind`, `value`, optional `interaction_id`, `source_text`, `perspective` |
| `follow_ups` | Something to do or ask | `person_id`, `title`, optional `due_at`, `completed_at`, `interaction_id` |

All rows have a UUID `id`, `owner_id` referencing the Supabase Auth user,
and `created_at` and `updated_at` timestamps. IDs and creation times default
in the database. Updates preserve the ID, owner and creation time and refresh
the update time. Timestamps represent instants and should be sent with a
timezone offset.

The owner is the account using the app. The person is the subject of a record.
A composite foreign key prevents linking a child to another owner's person.
An optional interaction must belong to the same owner and person. Deleting a
person deletes its interactions, memories and follow-ups. Deleting an
interaction clears its optional links from memories and follow-ups, preserving
those records. Deleting an Auth user cascades to their rows.

## Memory values

| Kind | Example value |
| --- | --- |
| `birthday` | `{"month":6,"day":12}` |
| `important_date` | `{"month":9,"day":3,"year":2025}` |
| `favorite` | `{"topic":"food","text":"noodle soup"}` |
| `fact`, `note`, `church_context` | `{"text":"Enjoys community gardening"}` |

Dates require valid integer month and day values. The optional year must be
a four-digit positive year. February 29 is allowed when the year is unknown.
For `important_date`, use `source_text` to describe what the date means.
Text values must be nonempty. Additional JSON keys are permitted and should
not be relied on by the initial API.

`perspective` is one of `volunteered`, `observation`, `interpretation` or
`unspecified` (default). Use it to distinguish what someone shared from an
owner's interpretation. Avoid storing unnecessary sensitive information.

## Access

Enable Supabase Auth and send the signed-in user's access token. Each table
has RLS and authenticated-only CRUD grants. Policies compare `auth.uid()` with
`owner_id` for reads and writes. Never place a secret or service-role key in
a client. Such keys can bypass RLS. The client can omit `owner_id`, which
defaults to the current user.

The migration includes indexes for person timelines, memory kinds and open
follow-ups. No embedding extension is required.

## Verification before real data

Apply the migration in a disposable Supabase project, then run
`psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f supabase/checks/verify_schema.sql`
using a local administrative connection. The script rolls back its fixtures.
With two test accounts,
verify that each can create, read, edit and delete their own records. Verify
that signed-out requests cannot access rows, that the second account cannot
read or mutate the first account's rows, and that cross-owner and cross-person
interaction links are rejected. Verify cascade and unlink behavior, invalid
dates, and export and deletion from the chosen client. Use fictional data only.

See the [API contract](API_CONTRACT.md) for request examples and proposed
question behavior.
