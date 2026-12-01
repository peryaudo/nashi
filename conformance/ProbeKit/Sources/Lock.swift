// SPDX-License-Identifier: Apache-2.0

import Foundation

/// A lock that is not recursive, made of the C library's mutex, which every platform ProbeKit
/// is built for has; the lock classes of Foundation are not on the Nashi target yet. A call the
/// C library refuses stops the run.
public final class ProbeLock: @unchecked Sendable {
    private let mutex: UnsafeMutablePointer<pthread_mutex_t>

    public init() {
        mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
        mutex.initialize(to: pthread_mutex_t())
        let status = pthread_mutex_init(mutex, nil)
        if status != 0 {
            probeKitFailure("a lock cannot be made (pthread_mutex_init gave \(status))")
        }
    }

    deinit {
        pthread_mutex_destroy(mutex)
        mutex.deinitialize(count: 1)
        mutex.deallocate()
    }

    public func lock() {
        let status = pthread_mutex_lock(mutex)
        if status != 0 {
            probeKitFailure("a lock cannot be taken (pthread_mutex_lock gave \(status))")
        }
    }

    public func unlock() {
        let status = pthread_mutex_unlock(mutex)
        if status != 0 {
            probeKitFailure("a lock cannot be released (pthread_mutex_unlock gave \(status))")
        }
    }
}
