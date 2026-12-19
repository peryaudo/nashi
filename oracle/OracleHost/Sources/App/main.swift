// SPDX-License-Identifier: Apache-2.0

// The entry point of OracleHost.app, built for the simulator by oracle/OracleHost/run.py
// together with the files of ../Core, the generated registration table, and the probes.
// Everything that does not need UIKit is in ../Core, where it is tested on Linux.

import Foundation
import ProbeKit
import UIKit

/// The directory in the app's data container that the oracle run writes the plan to and reads
/// the output from.
private func hostDirectory() -> URL {
    let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
    guard let first = documents.first else {
        fatalError("OracleHost: the app has no documents directory")
    }
    return first.appendingPathComponent("oracle")
}

/// The class names that have a documentation page, one per line, as the oracle run bundles them.
private func bundledPublicClassNames() -> Set<String> {
    guard let url = Bundle.main.url(forResource: "public-classes", withExtension: "txt"),
          let text = try? String(contentsOf: url, encoding: .utf8) else {
        fatalError("OracleHost: the bundle has no readable public-classes.txt")
    }
    return Set(text.split(separator: "\n").map(String.init))
}

@MainActor
private func step(_ run: HostRun) {
    guard run.runNext() else {
        exit(0)
    }
    // Each probe starts from the run loop, not from a block of the main queue, so that a probe
    // that drives the run loop also gets what it put on the main queue.
    RunLoop.main.perform {
        MainActor.assumeIsolated { step(run) }
    }
}

final class OracleHostDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        let run: HostRun
        do {
            try checkUIKitSnapshot()
            run = try HostRun(directory: hostDirectory(), table: registeredProbes(), publicClassNames: bundledPublicClassNames())
        } catch {
            FileHandle.standardError.write(Data("OracleHost: \(error)\n".utf8))
            exit(64)
        }
        RunLoop.main.perform {
            MainActor.assumeIsolated { step(run) }
        }
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(OracleHostDelegate.self))
