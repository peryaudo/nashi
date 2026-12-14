// SPDX-License-Identifier: Apache-2.0
// Types named by the signatures of URLProtocol and URLProtocolClient. Their members are not
// transcribed yet (docs/spec/Foundation/URLProtocol.md, Scope).

import ObjectiveC

@objc(NSURLSessionTask)
open class URLSessionTask: NSObject {}

@objc(NSCachedURLResponse)
open class CachedURLResponse: NSObject {}

@objc(NSURLAuthenticationChallenge)
open class URLAuthenticationChallenge: NSObject {}

@objc(NSURLCache)
open class URLCache: NSObject {
    public typealias StoragePolicy = NSURLCacheStoragePolicy
}
