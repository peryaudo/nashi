// SPDX-License-Identifier: Apache-2.0
// Types named by the signatures of URLProtocol and URLProtocolClient. Their members are not
// transcribed yet (docs/spec/Foundation/URLProtocol.md, Scope). URLCache, CachedURLResponse and
// URLCache.StoragePolicy are declared by the Foundation/URLCache area.

import ObjectiveC

@objc(NSURLSessionTask)
open class URLSessionTask: NSObject {}

@objc(NSURLAuthenticationChallenge)
open class URLAuthenticationChallenge: NSObject {}
