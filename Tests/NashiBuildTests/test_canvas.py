# SPDX-License-Identifier: Apache-2.0
"""A session's picture has each part a Canvas draws at its place (docs/spec/SwiftUI/Canvas.md)."""
import json
import os
from pathlib import Path
import signal
import struct
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, png_pixels


REPOSITORY = Path(__file__).resolve().parents[2]
DESCRIPTION = '''name: Sample
options:
  bundleIdPrefix: org.nashi
targets:
  Sample:
    type: application
    platform: iOS
    deploymentTarget: "18.0"
    sources: [Sources]
    info:
      path: Generated/Info.plist
      properties: {}
'''
# The canvas covers the screen, so a point of the drawing is three pixels of the picture each way.
SOURCE = '''import SwiftUI
import UIKit

@main
struct SampleApp: App {
    var body: some Scene {
        WindowGroup {
            Canvas { context, _ in
                func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> Path {
                    Path(CGRect(x: x, y: y, width: width, height: height))
                }
                func color(_ r: Double, _ g: Double, _ b: Double) -> GraphicsContext.Shading {
                    .color(red: r, green: g, blue: b)
                }
                context.fill(box(20, 100, 40, 40), with: color(1, 0, 0))
                context.stroke(box(80, 100, 40, 40), with: color(0, 1, 0), lineWidth: 8)
                context.fill(box(140, 100, 100, 40), with: .linearGradient(
                    Gradient(colors: [.black, .white]), startPoint: CGPoint(x: 140, y: 0), endPoint: CGPoint(x: 240, y: 0)))

                var turned = context
                turned.translateBy(x: 60, y: 160)
                turned.rotate(by: .degrees(90))
                turned.fill(box(0, 0, 20, 40), with: color(0, 0, 1))

                var clipped = context
                clipped.clip(to: RoundedRectangle(cornerRadius: 20).path(in: CGRect(x: 80, y: 160, width: 40, height: 40)))
                clipped.fill(box(80, 160, 40, 40), with: color(1, 0, 1))

                var layered = context
                layered.opacity = 0.5
                layered.drawLayer { layer in
                    layer.fill(box(140, 160, 40, 40), with: color(1, 0, 0))
                    layer.fill(box(160, 160, 40, 40), with: color(0, 0, 0))
                }

                var shadowed = context
                shadowed.addFilter(.shadow(color: Color(red: 0, green: 1, blue: 1), radius: 0, x: 40))
                shadowed.fill(box(20, 220, 30, 30), with: color(1, 1, 0))

                var blurred = context
                blurred.addFilter(.blur(radius: 4))
                blurred.fill(box(120, 220, 40, 40), with: color(0, 0, 0))

                var blended = context
                context.fill(box(200, 220, 40, 40), with: color(1, 1, 0))
                blended.blendMode = .multiply
                blended.fill(box(200, 220, 40, 40), with: color(0, 1, 1))

                let format = UIGraphicsImageRendererFormat()
                format.scale = 1
                let picture = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20), format: format).image { renderer in
                    UIColor(red: 1, green: 0.5, blue: 0, alpha: 1).setFill()
                    renderer.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
                }
                context.draw(Image(uiImage: picture), in: CGRect(x: 20, y: 280, width: 60, height: 40))

                context.draw(Text("Canvas").font(.title).foregroundStyle(Color(red: 0, green: 0.5, blue: 0)),
                             at: CGPoint(x: 100, y: 280), anchor: .topLeading)
            }
            .ignoresSafeArea()
        }
    }
}
'''


# No body reads the level: the renderer alone does. The style comes from above a canvas whose view does not change.
CHANGING = '''import SwiftUI

@main
struct SampleApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 0) {
                Leveled()
                Styling()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
        }
    }
}

struct Change: View {
    let action: () -> Void
    var body: some View {
        Button(action: action, label: { Color.gray.frame(width: 100, height: 100) })
    }
}

struct Leveled: View {
    @State private var level = 0.0

    var body: some View {
        VStack(spacing: 0) {
            Canvas { context, size in
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(red: level, green: 0, blue: 0))
            }
            .frame(width: 100, height: 100)
            Change { level = 1 }
        }
    }
}

struct Styling: View {
    @State private var styled = false

    var body: some View {
        VStack(spacing: 0) {
            Styled().foregroundStyle(styled ? Color(red: 0, green: 0, blue: 1) : Color(red: 0, green: 1, blue: 0))
            Change { styled = true }
        }
    }
}

struct Styled: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .foreground)
        }
        .frame(width: 100, height: 100)
    }
}
'''


class CanvasPictureTests(unittest.TestCase):
    def test_a_canvas_is_redrawn_after_a_change_of_state_or_environment(self):
        with tempfile.TemporaryDirectory(prefix="nashi-canvas-") as scratch:
            package = Path(scratch) / "app"
            for path, text in (("project.yml", DESCRIPTION), ("Sources/App.swift", CHANGING)):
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
                before = Path(scratch) / "before.png"
                command("screenshot", "-o", before)
                width = struct.unpack(">I", before.read_bytes()[16:20])[0]
                middle = width // 6  # The column is centred; points are a third of the picture's pixels.
                # Each button is under its canvas.
                command("tap", f"{middle},150")
                command("tap", f"{middle},350")
                after = Path(scratch) / "after.png"
                command("screenshot", "-o", after)
            finally:
                os.kill(pid, signal.SIGTERM)
            for image, first, second in ((before, (0, 0, 0), (0, 255, 0)), (after, (255, 0, 0), (0, 0, 255))):
                pixel = png_pixels(image.read_bytes())
                for y, expected in ((80, first), (250, second)):  # Below the status bar.
                    with self.subTest(picture=image.stem, at=y):
                        found = pixel(width // 2, 3 * y)
                        self.assertTrue(all(abs(a - b) <= 2 for a, b in zip(found, expected)), (found, expected))

    def test_each_part_of_a_canvas_is_at_its_place(self):
        with tempfile.TemporaryDirectory(prefix="nashi-canvas-") as scratch:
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
            width, height = struct.unpack(">II", data[16:24])
            pixel = png_pixels(data)

            white, black = (255, 255, 255), (0, 0, 0)

            def check(part, x, y, expected):
                with self.subTest(part=part, at=(x, y)):
                    found = pixel(3 * x + 1, 3 * y + 1)
                    self.assertTrue(all(abs(a - b) <= 2 for a, b in zip(found, expected)), (found, expected))

            check("fill", 40, 120, (255, 0, 0))
            check("outside the fill", 65, 120, white)
            check("stroke", 80, 120, (0, 255, 0))
            check("inside the stroke", 100, 120, white)
            for x in (141, 190, 238):
                level = round((x + 0.5 - 140) / 100 * 255)
                check("gradient", x, 120, (level, level, level))
            check("turned rectangle", 30, 170, (0, 0, 255))
            check("where the rectangle was before turning", 70, 190, white)
            check("clipped", 100, 180, (255, 0, 255))
            check("cut off by the clip", 83, 163, white)
            check("layer", 150, 180, (255, 128, 128))
            check("layer covers as a whole", 170, 180, (128, 128, 128))
            check("shadowed shape", 30, 235, (255, 255, 0))
            check("shadow", 75, 235, (0, 255, 255))
            check("blur inside", 140, 240, black)
            with self.subTest(part="blurred edge"):
                self.assertTrue(20 < pixel(3 * 120, 3 * 240)[0] < 235, pixel(3 * 120, 3 * 240))
            check("blend", 220, 240, (0, 255, 0))
            check("image", 50, 300, (255, 128, 0))
            check("outside the image", 85, 300, white)

            # Only the text is of this green.
            text = [(x, y) for x in range(width) for y in range(height)
                    if all(abs(a - b) <= 2 for a, b in zip(pixel(x, y), (0, 128, 0)))]
            self.assertGreater(len(text), 100)
            left, top = min(x for x, _ in text), min(y for _, y in text)
            right, bottom = max(x for x, _ in text), max(y for _, y in text)
            self.assertTrue(300 <= left <= 318 and 840 <= top <= 870, (left, top))
            self.assertTrue(500 <= right <= 640 and 890 <= bottom <= 940, (right, bottom))


if __name__ == "__main__":
    unittest.main()
