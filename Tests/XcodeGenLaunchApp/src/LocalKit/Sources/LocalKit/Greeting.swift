// SPDX-License-Identifier: Apache-2.0
public enum Greeting {
    public static func text(launchArguments: [String]) -> String {
        launchArguments.contains("--demo-evening") ? "Good evening" : "Hello"
    }
}
