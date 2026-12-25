# SPDX-License-Identifier: Apache-2.0
"""A session's picture has each part safe area insets and padding draw at its place
(docs/spec/SwiftUI/SafeAreaInsets.md)."""
import json
import os
from pathlib import Path
import signal
import struct
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, png_pixels
from test_canvas import DESCRIPTION, REPOSITORY


# On the 402 by 874 screen: 30 points of padding at the trailing edge, a 40 point column at the leading
# edge, and between them a bar of 50 points under the top inset and one over the bottom inset.
SOURCE = '''import SwiftUI

@main
struct SampleApp: App {
    var body: some Scene {
        WindowGroup {
            Color(red: 1, green: 0, blue: 0)
                .ignoresSafeArea()
                .safeAreaInset(edge: .top, spacing: 0) { Bar(title: "Above") }
                .safeAreaInset(edge: .bottom, spacing: 0) { Bar(title: "Below") }
                .safeAreaInset(edge: .leading, spacing: 0) {
                    Color(red: 1, green: 1, blue: 0).frame(width: 40)
                }
                .safeAreaPadding(.trailing, 30)
        }
    }
}

struct Bar: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.title)
            .foregroundStyle(Color(red: 0, green: 0, blue: 0))
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background { Color(red: 0, green: 1, blue: 0) }
    }
}
'''

# Lays one of the modifiers out with the amount its argument names.
TRAPS = '''import SwiftUI
import UIKit

@main
struct Traps {
    @MainActor static func main() {
        let amounts: [String: CGFloat] = ["finite": 4, "nan": .nan, "infinity": .infinity, "spacing": .nan]
        let name = CommandLine.arguments[1]
        let amount = amounts[name]!
        let view = Color.red
        let root = name == "spacing"
            ? AnyView(view.safeAreaInset(edge: .top, spacing: amount) { Color.blue.frame(height: 9) })
            : AnyView(view.safeAreaPadding(.bottom, amount))
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: root)
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
    }
}
'''


class SafeAreaInsetPictureTests(unittest.TestCase):
    def test_each_part_the_area_draws_is_at_its_place(self):
        with tempfile.TemporaryDirectory(prefix="nashi-safearea-") as scratch:
            package = Path(scratch) / "app"
            for path, text in (("project.yml", DESCRIPTION), ("Sources/App.swift", SOURCE)):
                (package / path).parent.mkdir(parents=True, exist_ok=True)
                (package / path).write_text(text)

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            session = command("run")["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                image = Path(scratch) / "screen.png"
                command("screenshot", "-o", image)
            finally:
                os.kill(pid, signal.SIGTERM)
            data = image.read_bytes()
            self.assertEqual(struct.unpack(">II", data[16:24]), (1206, 2622))
            pixel = png_pixels(data)
            red, green, yellow = (255, 0, 0), (0, 255, 0), (255, 255, 0)

            def check(part, x, y, expected):
                with self.subTest(part=part, at=(x, y)):
                    found = pixel(3 * x + 1, 3 * y + 1)
                    self.assertTrue(all(abs(a - b) <= 2 for a, b in zip(found, expected)), (found, expected))

            check("ignored top inset", 5, 5, red)
            check("ignored bottom inset", 200, 860, red)
            check("ignored added padding", 387, 437, red)
            check("modified view", 200, 437, red)
            check("leading column", 20, 70, yellow)
            check("leading column's end", 20, 835, yellow)
            check("beside the column", 42, 437, red)
            for part, top in (("top bar", 62), ("bottom bar", 790)):
                check(part, 42, top + 2, green)
                check(part, 370, top + 47, green)
                check(part + " ends at the padding", 374, top + 25, red)
                # The title stands in the middle of the bar, which spans 40 to 372.
                dark = [(x, y) for y in range(3 * top, 3 * (top + 50)) for x in range(3 * 40, 3 * 372)
                        if max(pixel(x, y)) < 100]
                with self.subTest(part=part + " title"):
                    self.assertGreater(len(dark), 100)
                    xs, ys = [x / 3 for x, _ in dark], [y / 3 for _, y in dark]
                    self.assertAlmostEqual((min(xs) + max(xs)) / 2, 206, delta=4)
                    self.assertAlmostEqual((min(ys) + max(ys)) / 2, top + 25, delta=6)
                    self.assertLess(max(xs) - min(xs), 120)
            check("under the top bar", 200, 114, red)
            check("over the bottom bar", 200, 788, red)

    def test_an_amount_that_is_not_finite_traps_with_the_member_name(self):
        with tempfile.TemporaryDirectory(prefix="nashi-safearea-") as scratch:
            source, executable = Path(scratch) / "Traps.swift", Path(scratch) / "traps"
            source.write_text(TRAPS)
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6", "-parse-as-library",
                 *flags["swiftc_flags"], str(source), *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            finite = subprocess.run([executable, "finite"], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(finite.returncode, 0, finite.stderr)
            inset = "View.safeAreaInset(edge:alignment:spacing:content:) with a spacing that is not finite"
            padding = "View.safeAreaPadding(_:) with a length that is not finite"
            for case, member in (("nan", padding), ("infinity", padding), ("spacing", inset)):
                with self.subTest(case):
                    trapped = subprocess.run([executable, case], capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertLess(trapped.returncode, 0, trapped.stderr)
                    self.assertIn(f"unimplemented API reached: {member} (declared at", trapped.stderr)


if __name__ == "__main__":
    unittest.main()
