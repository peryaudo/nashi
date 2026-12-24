// SPDX-License-Identifier: Apache-2.0

#if canImport(Glibc)
import Glibc

/// Whether the app is in the background. UIKit writes it; a framework below UIKit reads it,
/// also one that is first used while the app is already there.
public enum ApplicationPresence {
    private nonisolated(unsafe) static let lock: UnsafeMutablePointer<pthread_mutex_t> = {
        let lock = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
        precondition(pthread_mutex_init(lock, nil) == 0, "cannot make the application presence lock")
        return lock
    }()
    private nonisolated(unsafe) static var background = false

    public static var isInBackground: Bool {
        get {
            pthread_mutex_lock(lock)
            defer { pthread_mutex_unlock(lock) }
            return background
        }
        set {
            pthread_mutex_lock(lock)
            defer { pthread_mutex_unlock(lock) }
            background = newValue
        }
    }
}
#endif
