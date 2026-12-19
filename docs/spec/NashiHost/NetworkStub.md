<!-- SPDX-License-Identifier: Apache-2.0 -->
# Network fixtures (version 1)

`nashi run <app> --fixtures <directory>` enables exclusive fixture loading for
the new session. This is a Nashi interface for PROMPT.md §8 and §9.1.

The scenario's fixture directory contains `fixtures.json`, a UTF-8 JSON object
keyed by full URL strings, including the query. Each value has exactly three
members:

```json
{
  "https://example.invalid/items": {
    "status": 200,
    "headers": {"Content-Type": "application/json"},
    "body": "items.json"
  }
}
```

Status is an integer from 100 through 599. Headers map field names to strings;
duplicate field names ignoring case are invalid. Body names a regular file
relative to the fixture directory, with no parent traversal or symbolic links.
The file's bytes form the entire response body. Empty bodies use an empty file.
An empty manifest is valid and denies every URL. Duplicate JSON keys and invalid
or unreadable entries prevent launch.

The launcher creates `network-fixtures.json` in the private session directory
and sets `NASHI_NETWORK_FIXTURES` to its absolute path. The snapshot has the same
shape as the input manifest, with the body replaced by a base64 string of the
file contents. The framework reads this snapshot once per process. It compares
the request URL's absolute string to the manifest keys and delivers the HTTP
response and bytes through the normal URLSession transfer machinery. Fixture
mode takes precedence over user protocol classes and never consults the network
or cache. Response headers use the existing HTTPURLResponse representation.
Unmatched URLs fail with an NSURLErrorDomain resource-unavailable error whose
description and failing URL information identify the request. Unreadable
snapshots also fail closed. Without the option, ordinary URLSession protocol
handling is unchanged.

The integration test `BuildTests.test_network_fixtures` uses this format and
launches an executable loading distinct URLs through shared and ephemeral
URLSession instances. It also loads an unmatched URL and checks the error.
