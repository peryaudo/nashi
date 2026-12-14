<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLProtocol process-ending calls

The first iOS 26.2 oracle run recorded uncaught `NSInvalidArgumentException` for these calls.

- `can_init_subclass_alternate` called `canInit(with:)` on the metatype of a subclass without a
  request admission override. The input was a request for `nashi-test://example.invalid/alternate`.
  Call this method on a loaded protocol class with a concrete request admission implementation.
- `canonical_subclass_alternate` called `canonicalRequest(for:)` on the metatype of a subclass
  without a canonicalization override. The input was a PATCH request for
  `nashi-test://example.invalid/alternate` with an X-Probe header and two body bytes. Call this
  method on a loaded subclass with a concrete canonicalization implementation.
- `stop_inherited_alternate` called `stopLoading()` on a newly initialized subclass instance
  with no stop override, a POST request for `nashi-test://other.invalid/stop`, a test client and no
  cached response. Call this method on a subclass with a concrete stop implementation.

The replacement probes exercise the corresponding overrides through the base type. The
registration and request-based initialization probes exercise setup without making an abstract call.
