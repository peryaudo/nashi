<!-- SPDX-License-Identifier: Apache-2.0 -->
# Network fixtures (version 1)

`nashi run <app> --fixtures <directory>` enables fixture loading for
the new session, exclusive unless the run also has `--network live`. This is a Nashi interface for PROMPT.md §8 and §9.1.

The directory may be the scenario's app directory or its `fixtures/` child.
The app directory contains `scenario.json`, using the oracle's App scenario
(version 1) format in `oracle/README.md`. The `fixtures` array contains entries
with method, full URL string (including the query), file, and contentType.
For example, the fixture portion of the scenario is:

```json
{
  "fixtures": [
    {"method": "GET", "url": "https://example.invalid/items",
     "file": "fixtures/items.json", "contentType": "application/json"}
  ]
}
```

Responses use HTTP/1.1 and default to status 200 and the Content-Type header
given by contentType, matching the oracle's default. An optional `status`
is an integer from 100 through 599. An optional `headers` object maps field
names to strings and can override Content-Type. Duplicate field names ignoring
case are invalid. File names a regular file under the fixture directory, either
prefixed with `fixtures/` or relative to that directory, with no parent traversal
or symbolic links.
The file's bytes form the entire response body. Empty bodies use an empty file.
An empty fixtures array is valid and denies every URL. Duplicate JSON keys,
duplicate method and URL pairs, and invalid or unreadable entries prevent launch.

The launcher creates `network-fixtures.json` in the private session directory
and sets `NASHI_NETWORK_FIXTURES` to its absolute path. The snapshot is an object
keyed by URL, then method, containing objects with status, headers and body.
The body is a base64 string of the file contents. The framework reads this
snapshot once per process. It matches the request method and URL's absolute
string to the snapshot keys and delivers the HTTP
response and bytes through the normal URLSession transfer machinery. Fixture
mode takes precedence over user protocol classes and never consults the network
or cache. Response headers use the existing HTTPURLResponse representation.
With `--network live` an unmatched URLSession request goes on to the session's
protocol classes and then to the server
([URLSessionLive.md](../Foundation/URLSessionLive.md)). Otherwise unmatched URLs fail with an NSURLErrorDomain resource-unavailable error whose
description and failing URL information identify the request. Synchronous remote
Data reads (including NSData and String readers) use GET and the same snapshot
and missing-fixture error. Unreadable
snapshots also fail closed. Without the option, ordinary URLSession protocol
handling is unchanged.

The integration test `BuildTests.test_network_fixtures` uses this format and
launches an executable loading distinct URLs through shared and ephemeral
URLSession instances. It also reads through Data, NSData and String and checks
the errors from an unmatched method and unmatched URLs.
