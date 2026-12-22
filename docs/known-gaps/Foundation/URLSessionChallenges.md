<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: Foundation/URLSessionChallenges

See [the memo](../../spec/Foundation/URLSessionChallenges.md). The area covers challenges that a
custom `URLProtocol` makes and sends to its client. The following are not covered.

- Server trust. Nashi has no `Security` module, so there is no `SecTrust`:
  `URLProtectionSpace.serverTrust` and `URLCredential(trust:)` are not declared
  (`Foundation/URLCredential`). A protocol can still make a space whose authentication method is
  `NSURLAuthenticationMethodServerTrust`; only which delegate method receives it is in scope.
  Evaluating a trust, and what default handling does with one, are not covered.
- Client certificates. `SecIdentity` is missing for the same reason, so a credential with an
  identity and certificates cannot be made. `NSURLAuthenticationMethodClientCertificate` is
  likewise covered for delegate selection only. `URLProtectionSpace.distinguishedNames` of a real
  request is not covered.
- Real TLS challenges, and every challenge that the system's own HTTP loader makes from a
  server's response (`401`, `407`, NTLM and Negotiate exchanges, retries after a rejected
  credential, `previousFailureCount` counted by the loader). Nashi has no network (PROMPT.md §8).
- Credential storage: `URLSessionConfiguration.urlCredentialStorage`, `URLCredentialStorage`,
  and default credentials taken from storage.
- A challenge with only one of a failure response and an error, and the other cases under "Not
  probed" in the memo.

No public probe of the area is left failing.
