<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLSession: loads that reach a server

How a `URLSession` of the target sends requests in a run started with `nashi run --network live`
(ADR-0313, ADR-0325). The session, task and delegate semantics are those of
[URLSession.md](URLSession.md). The oracle cannot give the simulator a server of a test's own
(PROMPT.md §7: probes use no network), so no golden shows anything on this page. Statements
tagged with a page are own-words summaries of it; every other statement is a choice of Nashi's.

## Sources

Read 2026-12-23 as page data under `https://developer.apple.com/tutorials/data/documentation/foundation/`.

| Tag | Page under `https://developer.apple.com/documentation/foundation/` |
|---|---|
| [wait] | urlsessionconfiguration/waitsforconnectivity |
| [idle] | urlsessionconfiguration/timeoutintervalforrequest |
| [resource] (read 2026-12-25) | urlsessionconfiguration/timeoutintervalforresource |
| [redirect] | urlsessiontaskdelegate/urlsession(_:task:willperformhttpredirection:newrequest:completionhandler:) |

## Which requests leave the process

- `--network stub`, the default, sends none. A request that no `URLProtocol` and no injected
  response ([NetworkStub](../NashiHost/NetworkStub.md)) answers ends as
  [URLSession.md](URLSession.md) says.
- With `--network live` the first of these answers: an injected response; a protocol class of the
  session; for an `http` or `https` URL with a host, the server, through the system's `libcurl`.
  Other schemes end with -1002.
- The launcher passes the choice as `NASHI_NETWORK` (`stub` or `live`; another value ends the
  app). `NASHI_NETWORK_CA_FILE` names a PEM file of certificates to trust instead of the system's
  bundle file, as a device trusts an installed root.
- Background configurations still reach `nashiUnimplemented` at `resume()`.

## Order of delivery

One load delivers, in this order:

1. `taskIsWaitingForConnectivity`, once, only when it waits.
2. The server trust challenge, only for `https` and a delegate that implements a challenge method.
3. `didSendBodyData`, while the body is handed to the connection.
4. For each redirect, `willPerformHTTPRedirection`; a followed one starts again at 2.
5. The response, the data, the cache decision and the completion, as
   [URLSession.md](URLSession.md) states for a protocol's load (O1 to O6 and "Delivery before the
   end").

A refused redirect delivers the redirect response and its body as the task's result [redirect].

## Requests

- The fields sent are the request's, the configuration's additional ones, and a `Cookie` from the
  configuration's storage when the request and the configuration handle cookies and the request
  has none. `libcurl` adds `Host`, `Accept`, `Accept-Encoding` and the length. No `User-Agent`,
  `Accept-Language` or default `Content-Type` is added.
- The body is `httpBody`, or the whole of the body stream, read before sending. `POST`, `PUT` and
  `PATCH` without one send a length of 0. A header name or method that is no token, or a value
  with a line break or zero byte, ends the load with -1000 and nothing is sent.
- A content coding `libcurl` knows is undone.

## Redirects

301, 302, 303, 307 and 308 with a `Location` are redirects. 303 (except of `HEAD`), and 301 and
302 of a `POST`, continue as `GET` without body; the others keep method and body. A new scheme,
host or port drops `Authorization` and `Cookie`, and from
then on the configuration's additional fields of these names are left out of that task's requests;
a delegate may still set them on the request it returns. The counts of bytes sent start again with
each followed redirect. The limit of 16 and -1007 are those of
[URLSession.md](URLSession.md) U23.

## Cookies and cache

`Set-Cookie` fields are stored in the configuration's storage unless its accept policy is
`.never`; `.onlyFromMainDocumentDomain` uses the request's `mainDocumentURL`, else its URL.
Responses to `GET` without `no-store` may be cached. `returnCacheDataElseLoad` and
`returnCacheDataDontLoad` answer from the cache, the second with -1008 when it has nothing; every
other policy asks the server.

## Time and connectivity

- The request timeout is the request's own when the app gave one, else the configuration's. It
  starts again whenever bytes arrive or leave [idle], and does not end a suspended task or one
  whose delegate has not answered. The resource timeout runs from the start of the first load over
  waits and redirects. Both end with -1001. They are measured on the machine's time, in a session
  with the virtual clock too, since the server answers in that time (ADR-0325). An infinite value
  or one of 10^9 seconds or more sets no limit; zero, a negative value and NaN trap.
- A load whose end is handled after the resource limit does not succeed: it ends with -1001,
  whether the end or the limit's timer is handled first. [resource] counts the timer until the
  request completes or the interval is reached, whichever comes first, and Nashi takes a request to
  have completed when the session handles its end. A cache decision that answers after the limit
  also ends with -1001 and stores nothing. A cancelled task still ends with -999.
- The session is offline after `nashi network offline` ([PathMonitor](../Network/PathMonitor.md),
  N1 to N4). A load then fails with -1009, or waits when `waitsForConnectivity` is true, under the
  resource timeout only [wait]. A load in progress fails with -1005 [wait].
- Cancellation ends the task with -999 at once; the connection is closed within about a second.

### The clock of each timer and reading of time

| On the way of a live load | Clock |
|---|---|
| Request timeout, and its start again with each piece | Machine's |
| Resource timeout, and the look at it when an end is handled | Machine's |
| Waiting for connectivity | No timer of its own; the resource timeout ends it (machine's) |
| Name lookup, connecting (`libcurl` gives up after 300 s by its own default, with -1), transfer, and the look for a cancellation | Machine's (`libcurl` and the system) |
| Certificate dates | Machine's (the TLS library) |
| Retries | None are made |
| Cookie creation, `Max-Age`, `Expires` and expiry | The clock `Date()` reads: the session's. An app reads `expiresDate` against `Date()`, and `nashi clock advance` ages cookies. A server's `Expires` date is read on the session's calendar |
| Cached answers | No age or freshness is read |
| `Sources/Network` (`NWPathMonitor`) | Reads no time; a change comes with `nashi network` |
| Server trust and connectivity delegate calls | No limit of their own |
| `earliestBeginDate` | Not read |

What an app waits for (`Task.sleep`, timers) and an injected response stay on the session's clock
([VirtualClock](../NashiHost/VirtualClock.md)).

## Errors

| Cause | `URLError` code |
|---|---|
| Host name not found | -1003 `cannotFindHost` |
| No connection | -1004 `cannotConnectToHost` |
| Connection closed before the whole response | -1005 `networkConnectionLost` |
| Answer that is not HTTP | -1017 `cannotParseResponse` |
| Undecodable content | -1016 `cannotDecodeContentData` |
| TLS handshake failed, or unreadable certificate file | -1200 `secureConnectionFailed` |
| Certificate expired | -1201 `serverCertificateHasBadDate` |
| Self-signed, wrong host name, or another refusal | -1202 `serverCertificateUntrusted` |
| Chain to an unknown root | -1203 `serverCertificateHasUnknownRoot` |
| Certificate not yet valid | -1204 `serverCertificateNotYetValid` |
| Any other failure | -1 `unknown` |

The user info holds the failing URL and `libcurl`'s diagnostic as the description.

## Server trust

A delegate with a session or task challenge method is asked with
`NSURLAuthenticationMethodServerTrust` before the load, once for each request.
`cancelAuthenticationChallenge` cancels the task. `useCredential`, `performDefaultHandling` and
`rejectProtectionSpace` leave the certificate check as it is: there is no `SecTrust`, so a
delegate can refuse a server but cannot accept a certificate the check refuses.

## Not probed

No golden can settle these; a device or simulator against a server with the named input would.

- The fields iOS adds by itself, and whether it sets a form `Content-Type` on a `POST` body.
- The method, body and fields of each redirect status, and across hosts.
- The code for each certificate fault and for a failed handshake, and the user info of each error.
- The precedence of the two request timeouts, a timeout of zero, and `didSendBodyData` of a task
  with a completion handler (Nashi calls it).
- Whether a load that the server finishes within the resource limit, and that the app handles
  after it, succeeds on iOS.
- Whether iOS reads a server's `Expires` against its `Date` field or the device's clock.
- The answer of `returnCacheDataDontLoad` with nothing cached.
