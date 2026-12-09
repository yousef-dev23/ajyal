# Initiatives — open questions for the backend team

The Flutter Initiatives module (list, details, create/edit) currently runs on
an in-memory mock repository (`MockInitiativesRepository`). Every screen talks
only to the `InitiativesRepository` interface, so connecting the real API means
writing one API-backed implementation and changing one binding line
(`ensureInitiativesRepository()` in
`lib/features/initiatives/bindings/initiatives_bindings.dart`).

To write that implementation we need the answers below. **Everything here is a
question.** Nothing in this document describes an agreed or existing API, and
no endpoint paths are proposed. The frontend will follow whatever the backend
decides.

The field list the frontend assumes comes from the team data model: `id`,
`title`, `description`, `category`, `status`, `startDate`, `endDate?`,
`locationName`, `latitude?`, `longitude?`, `targetBeneficiaries`, `budget`,
`organizationId`, `coordinatorId?`.

---

## 1. Resources and routes

1. Which routes and HTTP methods serve: listing initiatives, fetching one
   initiative, creating, updating and deleting? (The frontend has not assumed
   any paths.)
2. Is the list served by one route for all roles, or are there separate routes
   (for example, a volunteer-facing list of public or active initiatives)?
3. Is there a route to list organizations for the create/edit form's
   organization picker? If so, which roles may call it, and is it paginated?

## 2. Response shape

4. Do initiative responses use the same success envelope as other modules
   (`{ success, message, data }`)? Is the single-initiative response `data`
   itself, or is it nested (for example `data.initiative`)?
5. For the paginated list, what is the exact pagination metadata: field names
   (`page`, `limit`, `total`, `totalPages`?) and location (`data.meta`,
   top-level `meta`, or something else)?
6. Are JSON keys camelCase (as in the data model), or snake_case?
7. Does an initiative include its organization as a nested object
   (`organization: { id, name }`), or only `organizationId`? The list cards and
   details page show the organization name, so without a nested object we would
   need an organizations lookup.
8. Is the coordinator's display name included (for example a nested
   `coordinator: { id, name }`)? The details page shows it when present.
9. Are related counts included, such as the number of events and of volunteer
   assignments? If so, under which field names? The UI shows them only when
   present.
10. Which fields can be `null` or omitted: `endDate`, `latitude`, `longitude`,
    `coordinatorId`, `description`, `budget`?

## 3. Enumerations

11. Are category values exactly `FOOD`, `HEALTH`, `EDUCATION`, `SHELTER`,
    `WATER`, `PSYCHOSOCIAL`, `OTHER`, and status values exactly `DRAFT`,
    `ACTIVE`, `COMPLETED`, `CANCELLED` (upper-case strings)?
12. Are any status transitions forbidden (for example `COMPLETED` → `DRAFT`, or
    creating directly as `ACTIVE`)? The form currently allows `DRAFT` or
    `ACTIVE` on create and any status on edit.
13. Should the frontend expect the enum lists to grow? (Unknown values are
    currently shown as `OTHER` / `DRAFT` rather than crashing.)

## 4. Search, filters, sorting and pagination

14. What are the query parameter names for page, page size, free-text search,
    sort field and sort direction? The UI currently sends a `ListQuery` with
    `page`, `limit`, `search`, `sortBy`, `order`, but these names are
    placeholders until confirmed.
15. Which fields does free-text search match (title, description, location,
    organization name)? Is it case-insensitive? Does it handle Arabic text,
    including different hamza and alef forms?
16. Which filters are supported, and under which parameter names: status,
    category, organization? Is a date-range filter (initiatives running between
    two dates) wanted?
17. Which sort fields are allowed? The UI offers newest (`createdAt`), start
    date and title. What is the default sort?
18. Is there a stable tie-breaker (for example `id`) when sort values are equal,
    so that items are not duplicated or skipped across pages?
19. What is the maximum page size? The UI offers 10, 20 and 50.
20. What happens when a page beyond the last one is requested: an empty list
    with correct `total`, or an error? The UI steps back to the last page when
    it gets an empty page with results remaining.

## 5. Roles and permissions

21. Can volunteers see initiatives in every status, or only `ACTIVE` ones? Does
    the server enforce this, or is the client expected to filter? The mock
    currently shows volunteers `ACTIVE` only, and returns "not found" for other
    initiatives.
22. Can a volunteer open the details of a non-active initiative by its id (for
    example from an old link)? If not, is the response 403 or 404?
23. Who can create initiatives: admins and coordinators?
24. Who can edit: admins always, and coordinators only for initiatives where
    they are the `coordinatorId`? Or can coordinators edit every initiative of
    their organization?
25. When a coordinator creates an initiative, is `coordinatorId` set
    automatically to that coordinator, or must the client send it? Can an admin
    assign or change the coordinator, and through which field?
26. Is delete admin-only? Is it a hard delete or a soft delete (archived)? What
    happens to the initiative's events and assignments?
27. Can an initiative that has events or assignments be deleted, or does the
    server reject it? If rejected, what status code and message come back?

## 6. Create and update payloads

28. Which fields are required on create? Are the frontend's limits acceptable
    (title 3–120 characters, description 20–2000, location up to 120,
    beneficiaries 1 to 1,000,000, budget 0 to 100,000,000), or does the server
    enforce different ones?
29. Is update a partial update (send only changed fields) or a full
    replacement? The frontend currently builds a full payload.
30. Can `organizationId` be changed after creation?
31. Does the server validate `endDate >= startDate`? The client does, and
    allows the same day.
32. How should the client clear an optional field such as `endDate`: send
    `null`, or omit it?
33. Are `latitude` and `longitude` expected now, or later with the maps module?
    The form currently keeps any stored coordinates unchanged and does not edit
    them.
34. What do validation errors look like for this module: the same
    `{ errors: [...] }` shape as elsewhere? Are field names included, so errors
    can be shown under the matching form field?

## 7. Dates, money and numbers

35. Are `startDate` and `endDate` date-only values (a calendar day) or full
    timestamps? If timestamps, in which timezone should the client send them?
    The client currently sends the user's local midnight converted to UTC ISO
    8601 (for Gaza, 1 Jan is sent as `…12-31T22:00:00Z`) and converts back to
    local time when reading. A date-only `YYYY-MM-DD` format would avoid the
    off-by-one-day risk.
36. What currency is `budget` in? The UI currently labels it as USD. Should it
    be ILS, or should the currency be configurable per initiative?
37. Is `budget` a decimal number with cents, or a whole number? Is it returned
    as a JSON number or a string?
38. Is `targetBeneficiaries` always an integer?

## 8. Errors and concurrency

39. Which status codes and messages are returned for not found (404),
    forbidden (403) and validation errors (400 or 422)? Are messages localized
    (Arabic and English) through a header, or English only?
40. Is there any optimistic-concurrency check (for example `updatedAt` or a
    version field) to prevent two people overwriting each other's edits?
41. Do create and update return the full saved initiative (including nested
    organization and counts), so the client can show it without another fetch?
