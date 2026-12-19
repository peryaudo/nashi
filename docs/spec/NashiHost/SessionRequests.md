<!-- SPDX-License-Identifier: Apache-2.0 -->
# Session requests (version 1)

Nashi's own interface, implementing the observation commands in PROMPT.md §8.
No Apple API behavior is defined here.

The launcher sets NASHI_SESSION_DIRECTORY to the absolute private directory
of the new session. An app can create a SessionRequestServer when launched
in a session and service requests on its UI-owning thread. Its tree provider
returns the complete snapshot JSON document and its screenshot provider returns
a SessionImage. Either provider may return nil when the content is unavailable.

The server and launcher use a Unix stream socket named requests.sock in
that directory. Both can address it through an open directory descriptor
under /proc/self/fd to avoid the Unix address length limit.

Each connection carries one request byte (1 for tree, 2 for screenshot).
The response starts with a status byte (0 for success, 1 for error), then
an unsigned 64-bit big-endian byte count, then exactly that many bytes.
The server closes the connection after the response. The payload is UTF-8
snapshot JSON for tree success, PNG for screenshot success, and a UTF-8
diagnostic for errors.

The image provider supplies positive integer point dimensions and a positive
integer scale. Pixel dimensions are the point dimensions multiplied by scale.
The pixel buffer is straight-alpha RGBA, row-major from the upper left,
with four bytes per pixel and no row padding. Overflow or a mismatched
buffer length produces an error. NashiHost encodes those pixels with libpng
without resampling.

The CLI selects the latest session by default or an explicit session ID.
It prints the tree document directly and writes the PNG to the requested
path. An unavailable provider or session request server produces a diagnostic
and a failing exit status. Connection retries allow the app time to start.
