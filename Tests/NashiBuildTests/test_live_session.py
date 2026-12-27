# SPDX-License-Identifier: Apache-2.0
"""The live stream of a session, driven by a client of its own.

Wire format: docs/spec/NashiHost/SessionRequests.md, "Live stream".
"""
import contextlib
import fcntl
import json
import math
import os
from pathlib import Path
import select
import shutil
import signal
import socket
import struct
import subprocess
import tempfile
import termios
import time
import unittest

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300
# Far longer than a picture takes: nothing that was due arrives after it.
QUIET = 3
MANIFEST = """// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription
let package = Package(
    name: "MinimalApp",
    platforms: [.iOS(.v18)],
    targets: [.executableTarget(name: "MinimalApp")]
)
"""

# Each row of the scroll view has its own gray, so a picture shows which row is where.
UIKIT_APP = """import UIKit
import Foundation

func log(_ line: String) { print(line); fflush(nil) }

class TouchView: UIView {
    func note(_ phase: String, _ touches: Set<UITouch>, _ event: UIEvent?) {
        for touch in touches {
            let now = touch.location(in: nil), before = touch.previousLocation(in: nil)
            log("\\(name) \\(phase) \\(Int(now.x)),\\(Int(now.y)) from \\(Int(before.x)),\\(Int(before.y)) "
                + "of \\(event?.allTouches?.count ?? 0)")
        }
    }
    var name = ""
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { note("began", touches, event) }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { note("moved", touches, event) }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { note("ended", touches, event) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { note("cancelled", touches, event) }
}

class Field: UITextField {
    override func insertText(_ text: String) { super.insertText(text); log("insert \\(text) gives \\(self.text ?? "")") }
    override func deleteBackward() { super.deleteBackward(); log("delete gives \\(text ?? "")") }
}

class LiveDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 100, width: 402, height: 300))
    @objc func tapped() { log("tapped") }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view.backgroundColor = .white
        scroll.contentSize = CGSize(width: 402, height: 1000)
        for index in 0..<10 {
            let row = TouchView(frame: CGRect(x: 0, y: index * 100, width: 402, height: 100))
            row.name = "row\\(index)"
            let gray = CGFloat(index * 20) / 255
            row.backgroundColor = UIColor(red: gray, green: gray, blue: gray, alpha: 1)
            row.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
            scroll.addSubview(row)
        }
        controller.view.addSubview(scroll)
        let pad = TouchView(frame: CGRect(x: 0, y: 500, width: 402, height: 150))
        pad.name = "pad"
        pad.isMultipleTouchEnabled = true
        pad.backgroundColor = .red
        controller.view.addSubview(pad)
        let single = TouchView(frame: CGRect(x: 0, y: 660, width: 402, height: 60))
        single.name = "single"
        controller.view.addSubview(single)
        let field = Field(frame: CGRect(x: 10, y: 440, width: 200, height: 40))
        controller.view.addSubview(field)
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(LiveDelegate.self))
"""

LIST_APP = """import SwiftUI
import Foundation

@main struct ListApp: App {
    var body: some Scene {
        WindowGroup {
            List(0..<60, id: \\.self) { index in
                Text("Row \\(index)").onTapGesture { print("pressed \\(index)"); fflush(nil) }
            }
        }
    }
}
"""

# The margins put the cards at 30 and the content at 46. Fixed heights put the boxes where the test looks.
STYLED_LIST_APP = """import SwiftUI
import Foundation

func log(_ line: String) { print(line); fflush(nil) }

struct Root: View {
    @State private var names = ["one", "two", "three"]
    var body: some View {
        List {
            Section {
                Color(red: 0, green: 0, blue: 1).frame(width: 60, height: 40)
                    .listRowSeparatorTint(Color(red: 1, green: 0, blue: 0))
                Color(red: 0, green: 0, blue: 1).frame(width: 60, height: 40)
                    .listRowInsets(.leading, 40)
                    .listRowBackground(Color(red: 1, green: 1, blue: 0))
            } header: {
                Text("HEADING").frame(height: 20)
            } footer: {
                Text("FOOTING").frame(height: 20)
            }
            ForEach(names, id: \\.self) { name in
                Text(name).frame(height: 40)
            }
            .onDelete { log("delete \\(Array($0))"); names.remove(atOffsets: $0) }
            .onMove { log("move \\(Array($0)) \\($1)"); names.move(fromOffsets: $0, toOffset: $1) }
        }
        .contentMargins(.horizontal, 30)
        .scrollContentBackground(.hidden)
        .background(Color(red: 0, green: 1, blue: 0))
    }
}

@main struct StyledListApp: App {
    var body: some Scene { WindowGroup { Root() } }
}
"""

# The styled list with taps to count, whose main thread is kept busy while the session holds a file `busy`.
BUSY_APP = (STYLED_LIST_APP
    .replace(""".listRowSeparatorTint(Color(red: 1, green: 0, blue: 0))""",
             """.listRowSeparatorTint(Color(red: 1, green: 0, blue: 0))
                    .onTapGesture(count: 2) { log("double tap") }""")
    .replace(""".listRowBackground(Color(red: 1, green: 1, blue: 0))""",
             """.listRowBackground(Color(red: 1, green: 1, blue: 0))
                    .onTapGesture { log("single tap") }""")
    .replace("""@main struct StyledListApp: App {""",
             """@main struct StyledListApp: App {
    init() {
        let busy = ProcessInfo.processInfo.environment["NASHI_SESSION_DIRECTORY"]! + "/busy"
        // A thread looks in the machine's time: a `Timer` rests with the session's clock between inputs.
        DispatchQueue.global().async {
            while true {
                if FileManager.default.fileExists(atPath: busy) {
                    DispatchQueue.main.sync {
                        log("busy")
                        while FileManager.default.fileExists(atPath: busy) { Thread.sleep(forTimeInterval: 0.01) }
                    }
                }
                Thread.sleep(forTimeInterval: 0.05)
            }
        }
    }
"""))


KEPT_ROW_APP = """import SwiftUI

struct Unchanged: ViewModifier {
    func body(content: Content) -> some View { content }
}

struct Root: View {
    private var red: Color { Color(red: 1, green: 0, blue: 0) }
    private var mark: some View { Color(red: 0, green: 0, blue: 1).frame(width: 40, height: 40) }
    var body: some View {
        List {
            ForEach(["one", "two"], id: \\.self) { name in Text(name).frame(height: 40) }
                .listRowBackground(Group { Color(red: 1, green: 1, blue: 0) })
            mark.listRowBackground(red).modifier(Unchanged())
            mark.listRowBackground(red).ignoresSafeArea()
            mark.listRowBackground(red).aspectRatio(1, contentMode: .fit)
            mark.listRowBackground(red).hidden()
            mark
        }
    }
}

@main struct KeptRowApp: App {
    var body: some Scene { WindowGroup { Root() } }
}
"""


# A finger starts a timer of half a second; each touch is noted with its timestamp.
HELD_APP = """import UIKit
import Foundation

func log(_ line: String) { print(line); fflush(nil) }

class HeldView: UIView {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        log("began \\(touches.first!.timestamp)")
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { _ in log("fired") }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        log("ended \\(touches.first!.timestamp)")
    }
}

class HeldDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view = HeldView(frame: window.bounds)
        controller.view.backgroundColor = .white
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(HeldDelegate.self))
"""


SLEEPING_APP = """import UIKit
import Foundation

class BusyView: UIView {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        print("busy")
        fflush(nil)
        Thread.sleep(forTimeInterval: 30)
        print("free")
        fflush(nil)
    }
}

class BusyDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view = BusyView(frame: window.bounds)
        controller.view.backgroundColor = .white
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(BusyDelegate.self))
"""


# A scroll view with a mark at the top of its content, over a pad that says where and when each touch was.
SWIPE_APP = """import UIKit
import Foundation

func log(_ line: String) { print(line); fflush(nil) }

class Pad: UIView {
    func note(_ phase: String, _ touches: Set<UITouch>) {
        let touch = touches.first!
        let place = touch.location(in: nil)
        log("\\(phase) \\(Int(place.x.rounded())) \\(Int(place.y.rounded())) \\(touch.timestamp)")
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { note("began", touches) }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { note("moved", touches) }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { note("ended", touches) }
}

class SwipeDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view.backgroundColor = .white
        let scroll = UIScrollView(frame: CGRect(x: 0, y: 100, width: 402, height: 300))
        scroll.contentSize = CGSize(width: 402, height: 1000)
        scroll.addSubview(UIView(frame: CGRect(x: 0, y: 0, width: 402, height: 77)))
        controller.view.addSubview(scroll)
        let pad = Pad(frame: CGRect(x: 0, y: 500, width: 402, height: 150))
        pad.backgroundColor = .red
        controller.view.addSubview(pad)
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(SwipeDelegate.self))
"""

SCROLL_APP = """import SwiftUI

@main struct ScrollApp: App {
    var body: some Scene {
        WindowGroup {
            ScrollView {
                LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders, .sectionFooters]) {
                    Section {
                        ForEach(0..<30, id: \\.self) { index in
                            VStack(alignment: .leading, spacing: 0) { Text("Row \\(index)").font(.system(size: 30)) }
                                .frame(maxWidth: .infinity, minHeight: 100, maxHeight: 100, alignment: .leading)
                                .background(Color(red: 1, green: 0, blue: 0))
                        }
                    } header: {
                        Text("HEAD").font(.system(size: 40))
                            .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 60, alignment: .leading)
                            .background(Color(red: 0, green: 0, blue: 1))
                    } footer: {
                        Text("FOOT").font(.system(size: 40))
                            .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 60, alignment: .leading)
                            .background(Color(red: 0, green: 1, blue: 0))
                    }
                }
            }
            .background(Color(red: 1, green: 1, blue: 0))
        }
    }
}
"""


SCROLL_ROWS_APP = """import SwiftUI

struct Strip: View {
    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0, pinnedViews: [.sectionHeaders, .sectionFooters]) {
                Section {
                    ForEach(0..<20, id: \\.self) { index in
                        Text("\\(index)").font(.system(size: 30)).frame(width: 100, height: 100)
                            .background(Color(red: 1, green: 0, blue: 0))
                    }
                } header: {
                    Text("H").font(.system(size: 40)).frame(width: 60, height: 100)
                        .background(Color(red: 0, green: 0, blue: 1))
                } footer: {
                    Text("F").font(.system(size: 40)).frame(width: 60, height: 100)
                        .background(Color(red: 0, green: 1, blue: 0))
                }
            }
        }
        .frame(height: 100)
    }
}

@main struct ScrollRowsApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            Strip()
                            Toggle(isOn: .constant(false)) { Text("Switch") }.frame(height: 50)
                            ForEach(0..<30, id: \\.self) { _ in
                                Color(red: 1, green: 0, blue: 0).frame(width: 200, height: 40)
                            }
                            .padding(.leading, 20)
                            .scaleEffect(1).animation(.default, value: 0).listRowSeparator(.hidden)
                            .pickerStyle(.segmented).progressViewStyle(.circular)
                            .onTapGesture { print("row"); fflush(nil) }
                        }
                        ScrollView(.horizontal) {
                            LazyHStack {
                                Text("far").onAppear { print("far"); fflush(nil) }
                            }
                        }
                    }
                }
                .navigationTitle("Title")
            }
        }
    }
}
"""


SCROLL_SEARCH_APP = """import SwiftUI

struct Searching: View {
    @State private var query = ""
    var body: some View {
        NavigationStack {
            ScrollView {
                ForEach(0..<40, id: \\.self) { index in
                    Text("Row \\(index)").frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            .searchable(text: $query)
            .onChange(of: query) { print(query); fflush(nil) }
        }
    }
}

@main struct ScrollSearchApp: App {
    var body: some Scene { WindowGroup { Searching() } }
}
"""


SECTIONS_APP = """import SwiftUI

@main struct SectionsApp: App {
    var body: some Scene {
        WindowGroup {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                        ForEach(0..<5) { section in
                            Section {
                                ForEach(1..<9) { row in
                                    (section * 100 + row == 204 ? Color(red: 0, green: 1, blue: 0)
                                                                : Color(red: 1, green: 0, blue: 0))
                                        .frame(height: 56)
                                        .id(section * 100 + row)
                                }
                            } header: {
                                Color(red: 0, green: 0, blue: 1).frame(height: 40)
                            }
                        }
                    }
                }
                .onAppear { proxy.scrollTo(204, anchor: .center) }
            }
        }
    }
}
"""


# Its rows differ in width, and each is as wide as offered only after its parts are added up, to a rounding.
SHELF_APP = """import SwiftUI

@main struct ShelfApp: App {
    var body: some Scene { WindowGroup { ShelfView() } }
}

struct ShelfView: View {
    private let shelves = ["Sodas", "Teas", "Coffees", "Juices", "Desserts"]
    private let colors: [Color] = [.pink, .green, .brown, .orange, .purple]
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    ForEach(0..<5, id: \\.self) { shelf in
                        Section {
                            ForEach(1..<9, id: \\.self) { item in
                                HStack(spacing: 14) {
                                    Circle().fill(colors[shelf]).frame(width: 34, height: 34)
                                    Text("\\(shelves[shelf]) number \\(item)")
                                    Spacer()
                                    Text("\\(item * 2 + shelf).50").foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 20)
                                .frame(height: 56)
                                .id(shelf * 100 + item)
                            }
                        } header: {
                            Text(shelves[shelf]).font(.headline).padding(.horizontal, 20).padding(.vertical, 10)
                        }
                    }
                }
            }
            .onAppear { proxy.scrollTo(204, anchor: .center) }
        }
    }
}
"""


SCROLL_POSITION_APP = """import SwiftUI

struct Feed: View {
    @State private var rows = Array(0..<20)
    @State private var position = ScrollPosition(idType: Int.self)

    func note(_ line: String) { print(line); fflush(nil) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(rows, id: \\.self) { index in
                        Text("Row \\(index)")
                            .frame(maxWidth: .infinity, minHeight: 100)
                            .background(index % 2 == 0 ? Color(red: 1, green: 0, blue: 0) : Color(red: 0, green: 1, blue: 0))
                            .onAppear {
                                if index == rows.count - 1 && rows.count < 30 {
                                    rows += Array(rows.count..<rows.count + 10)
                                    note("grown \\(rows.count)")
                                }
                            }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollPosition($position)
            .onScrollPhaseChange { old, new in note("\\(old)>\\(new)") }
            .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y > 100 } action: { _, new in note("past \\(new)") }
            .onChange(of: position) { note("at \\(position.viewID(type: Int.self) ?? -1) \\(position.isPositionedByUser)") }
            Button { position.scrollTo(id: 0) } label: { Color(red: 0, green: 0, blue: 1).frame(height: 60) }
        }
    }
}

@main struct ScrollPositionApp: App {
    var body: some Scene { WindowGroup { Feed() } }
}
"""


SCROLL_LIFT_APP = """import SwiftUI

struct Aligned: View {
    @State private var text = ""
    @State private var dismisses = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            TextField("Name", text: $text).focused($focused).frame(height: 40)
            Button { dismisses = true } label: { Color(red: 0, green: 0, blue: 1).frame(height: 60) }
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(0..<20, id: \\.self) { index in
                        (index % 2 == 0 ? Color(red: 1, green: 0, blue: 0) : Color(red: 0, green: 1, blue: 0))
                            .frame(height: 100)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollDismissesKeyboard(dismisses ? .immediately : .never)
        }
        .onAppear { focused = true }
        .onChange(of: focused) { _, new in print("focused \\(new)"); fflush(nil) }
    }
}

@main struct ScrollLiftApp: App {
    var body: some Scene { WindowGroup { Aligned() } }
}
"""


SCROLL_ID_APP = """import SwiftUI

struct Identified: View {
    @State private var current: Int?

    var body: some View {
        ScrollView {
            Color(red: 0, green: 0, blue: 1).frame(height: 150).id(100)
            VStack(spacing: 0) {
                ForEach(0..<20, id: \\.self) { index in
                    (index % 2 == 0 ? Color(red: 1, green: 0, blue: 0) : Color(red: 0, green: 1, blue: 0))
                        .frame(height: 100)
                }
            }
            .scrollTargetLayout()
        }
        .scrollPosition(id: $current)
        .onChange(of: current) { _, new in print("at \\(new ?? -1)"); fflush(nil) }
    }
}

@main struct ScrollIDApp: App {
    var body: some Scene { WindowGroup { Identified() } }
}
"""

SCROLL_TO_Y_APP = """import SwiftUI

struct Jumping: View {
    @State private var position = ScrollPosition()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(0..<20, id: \\.self) { index in
                        (index % 2 == 0 ? Color(red: 1, green: 0, blue: 0) : Color(red: 0, green: 1, blue: 0))
                            .frame(height: 100)
                    }
                }
            }
            .scrollPosition($position)
            .onScrollGeometryChange(for: Int.self) { Int(($0.contentOffset.y + $0.contentInsets.top).rounded()) }
                action: { _, new in print("y \\(new)"); fflush(nil) }
            Button { position.scrollTo(y: 420) } label: { Color(red: 0, green: 0, blue: 1).frame(height: 60) }
        }
    }
}

@main struct ScrollToYApp: App {
    var body: some Scene { WindowGroup { Jumping() } }
}
"""


SCROLL_ROWS_CHANGE_APP = """import SwiftUI

struct Changing: View {
    @State private var rows = Array(0..<30)
    @State private var position = ScrollPosition(edge: .top)

    func note(_ line: String) { print(line); fflush(nil) }

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Button { rows.append(rows.count); proxy.scrollTo(0) } label: { Color(red: 0, green: 0, blue: 1) }
                    Button { rows.removeFirst() } label: { Color(red: 0, green: 0, blue: 0) }
                }
                .frame(height: 60)
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(rows, id: \\.self) { index in
                            (index % 2 == 0 ? Color(red: 1, green: 0, blue: 0) : Color(red: 0, green: 1, blue: 0))
                                .frame(height: 100)
                        }
                    }
                }
                .scrollPosition($position)
                .onScrollGeometryChange(for: Int.self) { Int($0.contentOffset.y.rounded()) } action: { _, new in
                    note("y \\(new)")
                }
                .onChange(of: position) { note("user \\(position.isPositionedByUser)") }
            }
        }
    }
}

@main struct ScrollRowsChangeApp: App {
    var body: some Scene { WindowGroup { Changing() } }
}
"""


class Client:
    BEGAN, MOVED, ENDED, CANCELLED = 1, 2, 3, 4

    def __init__(self, session):
        self.socket = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self.socket.settimeout(HANG_LIMIT)
        directory = os.open(session, os.O_RDONLY | os.O_DIRECTORY)
        try:
            deadline = time.monotonic() + HANG_LIMIT
            while True:
                try:
                    self.socket.connect(f"/proc/self/fd/{directory}/requests.sock")
                    break
                except (FileNotFoundError, ConnectionRefusedError):
                    if time.monotonic() > deadline:
                        raise
                    time.sleep(0.05)
        finally:
            os.close(directory)
        self.socket.sendall(b"\x0e")
        self.picture = None
        self.owes_ready = False

    def close(self):
        self.socket.close()

    def read(self, count):
        data = bytearray()
        while len(data) < count:
            part = self.socket.recv(min(count - len(data), 1 << 20))
            if not part:
                raise EOFError("the stream ended")
            data += part
        return bytes(data)

    def arrives(self, wait):
        return bool(select.select([self.socket], [], [], wait)[0])

    def receive(self):
        kind = self.read(1)
        if kind == b"\x02":
            return self.read(struct.unpack(">I", self.read(4))[0]).decode()
        if kind != b"\x01":
            raise ValueError(f"unknown message {kind}")
        width, height, scale, x, y = struct.unpack(">IIIdd", self.read(28))
        self.picture = (width, height, scale, x, y, self.read(width * height * 4))
        self.owes_ready = True
        return self.picture

    def ready(self):
        self.socket.sendall(b"\x01")
        self.owes_ready = False

    def settle(self):
        """Takes pictures until none follows, and returns the last."""
        if self.picture is None:
            self.receive()
        while True:
            if self.owes_ready:
                self.ready()
            if not self.arrives(QUIET):
                return self.picture
            self.receive()

    def until(self, condition):
        """Takes pictures until one satisfies `condition`; rendering one may take seconds."""
        deadline = time.monotonic() + HANG_LIMIT
        while self.picture is None or not condition():
            if self.owes_ready:
                self.ready()
            if not self.arrives(max(0, deadline - time.monotonic())):
                raise AssertionError("the picture awaited did not arrive")
            self.receive()

    def rows(self):
        return self.pixel(200, 150)[0], self.pixel(200, 250)[0]

    def pixel(self, x, y):
        width, _, scale, *_, data = self.picture
        offset = (int(y * scale) * width + int(x * scale)) * 4
        return tuple(data[offset:offset + 4])

    def wait_until_read(self):
        """Waits until the app has taken all this client sent, for input it logs nothing about.

        The app carries out what it took before it looks at another connection.
        """
        deadline = time.monotonic() + HANG_LIMIT
        while struct.unpack("i", fcntl.ioctl(self.socket, termios.TIOCOUTQ, bytes(4)))[0]:
            if time.monotonic() > deadline:
                raise AssertionError("the app did not read what was sent")
            time.sleep(0.01)

    def touch(self, phase, finger, x, y, at=None):
        """`at` is the time of this client's own at which the finger did it; without it, the app's reading is."""
        if at is None:
            self.socket.sendall(struct.pack(">BBBdd", 2, phase, finger, x, y))
        else:
            self.socket.sendall(struct.pack(">BBBddd", 4, phase, finger, x, y, at))

    def tap(self, x, y, at):
        self.touch(self.BEGAN, 0, x, y, at)
        self.touch(self.ENDED, 0, x, y, at + 0.05)

    def key(self, down, text):
        data = text.encode()
        self.socket.sendall(struct.pack(">BBH", 3, 1 if down else 2, len(data)) + data)


# A text field of each kind in each container of a navigation stack. The button at the trailing
# edge shows the next case, the one at the leading edge gives the first field the focus, and typing
# "0" or "!" writes the focus state or closes the sheet.
FIELDS_APP = """import SwiftUI

func log(_ line: String) { print(line); fflush(nil) }

struct Asked: EnvironmentKey { static let defaultValue = 0 }
extension EnvironmentValues {
    var asked: Int { get { self[Asked.self] } set { self[Asked.self] = newValue } }
}

struct Fields: View {
    let name: String
    var button = false
    var close: () -> Void = {}
    @Environment(\\.asked) private var asked
    @State private var one = ""
    @State private var many = ""
    @State private var secret = ""
    @FocusState private var focus: Int?

    var body: some View {
        Group {
            TextField("one", text: $one).focused($focus, equals: 1).submitLabel(.next)
                .onSubmit { log("\\(name) submit \\(one)") }
            TextField("many", text: $many, axis: .vertical).focused($focus, equals: 2)
            SecureField("secret", text: $secret).focused($focus, equals: 3)
                .onSubmit { log("\\(name) submit \\(secret)") }
            if button { Button("focus") { focus = 1 } }
        }
        .onChange(of: one) { log("\\(name) one \\(one)") }
        .onChange(of: many) { log("\\(name) many \\(many)") }
        .onChange(of: secret) {
            log("\\(name) secret \\(secret)")
            if secret.hasSuffix("0") { focus = nil }
            if secret.hasSuffix("!") { close() }
        }
        .onChange(of: focus) { log("\\(name) focus \\(focus ?? 0)") }
        .onChange(of: asked) { focus = 1 }
    }
}

struct Plain: View {
    let name: String
    var body: some View {
        VStack { Fields(name: name); Spacer() }
    }
}

struct ContentView: View {
    @State private var shown = 0
    @State private var asked = 0
    @State private var sheet = false
    @State private var cover = false
    @State private var under = ""
    @State private var query = ""

    var body: some View {
        Group {
            switch shown {
            case 0: NavigationStack { Plain(name: "root") }
            case 1: NavigationStack {
                ScrollView { Text("content") }.safeAreaInset(edge: .bottom) { VStack { Fields(name: "inset") } }
            }
            case 2: NavigationStack { VStack { ScrollView { Text("content") }; Fields(name: "under") } }
            case 3: NavigationStack { List { Fields(name: "list") } }
            case 4: NavigationStack { Form { Fields(name: "form") } }
            case 5: NavigationStack { ScrollView { VStack { Fields(name: "scroll") } } }
            case 6: NavigationStack {
                VStack {
                    NavigationLink("push") { Plain(name: "pushed") }
                    TextField("below", text: $under).padding(.top, 300)
                        .onChange(of: under) { log("below \\(under)") }
                    Spacer()
                }
            }
            case 7: TabView {
                Tab("first", systemImage: "star") { NavigationStack { Plain(name: "first") } }
                Tab("second", systemImage: "circle") { NavigationStack { Form { Fields(name: "second") } } }
            }
            case 8: NavigationStack {
                VStack {
                    Button("sheet") { sheet = true }
                    Button("cover") { cover = true }
                    Spacer()
                }
                .sheet(isPresented: $sheet) {
                    NavigationStack { List { Fields(name: "sheet", button: true) { sheet = false } } }
                }
                .fullScreenCover(isPresented: $cover) {
                    NavigationStack { Form { Fields(name: "cover") { cover = false } } }
                }
            }
            default: NavigationStack {
                List { Text("row") }.searchable(text: $query)
                    .onChange(of: query) { log("search \\(query)") }
            }
            }
        }
        .environment(\\.asked, asked)
        .overlay(alignment: .leading) { Button("focus") { asked += 1 } }
        .overlay(alignment: .trailing) { Button("next") { shown += 1; log("case \\(shown)") } }
    }
}

@main struct MinimalApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}
"""


# The same fields with a search field, in a list or a form of each screen a navigation stack can be in.
PLACES_APP = FIELDS_APP[:FIELDS_APP.index("struct Plain")] + """struct Screen: View {
    let name: String
    @State private var query = ""

    var body: some View {
        Group {
            if inForm { Form { Fields(name: name) } } else { List { Fields(name: name) } }
        }
        .searchable(text: $query)
        .onChange(of: query) { log("\\(name) search \\(query)") }
    }
}

struct ContentView: View {
    @State private var shown = 0
    @State private var sheet = false
    @State private var cover = false

    var next: some View {
        Button("next") { sheet = false; cover = false; shown += 1; log("case \\(shown)") }
    }

    var body: some View {
        Group {
            switch shown {
            case 0: NavigationStack { Screen(name: "root") }
            case 1: NavigationStack {
                VStack { NavigationLink("open") { Screen(name: "pushed") }; Spacer() }
            }
            case 2: TabView {
                Tab("first", systemImage: "star") { NavigationStack { Text("first") } }
                Tab("second", systemImage: "circle") { NavigationStack { Screen(name: "tab") } }
            }
            case 3: NavigationStack { VStack { Button("open") { sheet = true }; Spacer() } }
            default: NavigationStack { VStack { Button("open") { cover = true }; Spacer() } }
            }
        }
        .overlay(alignment: .trailing) { next }
        .sheet(isPresented: $sheet) {
            NavigationStack { Screen(name: "sheet") }.overlay(alignment: .trailing) { next }
        }
        .fullScreenCover(isPresented: $cover) {
            NavigationStack { Screen(name: "cover") }.overlay(alignment: .trailing) { next }
        }
    }
}

@main struct MinimalApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}
"""

# More fields than a screen holds, so that some lie under the tab bar or the bottom toolbar.
BARS_APP = """import SwiftUI

func log(_ line: String) { print(line); fflush(nil) }

struct Many: View {
    let name: String
    @State private var texts = [String](repeating: "", count: 20)

    var body: some View {
        Form {
            ForEach(0..<20, id: \\.self) { index in
                TextField("row", text: $texts[index]).onChange(of: texts[index]) { log("\\(name) \\(index) \\(texts[index])") }
            }
        }
    }
}

struct ContentView: View {
    @State private var tab = 0
    @State private var alone = false

    var body: some View {
        if alone {
            NavigationStack {
                Many(name: "under")
                    .toolbar {
                        ToolbarItem(placement: .bottomBar) { Button("bar") { log("bar") } }
                    }
            }
        } else {
            TabView(selection: $tab) {
                Tab("first", systemImage: "star", value: 0) { NavigationStack { Many(name: "first") } }
                Tab("second", systemImage: "circle", value: 1) { Button("leave") { alone = true } }
            }
            .onChange(of: tab) { log("tab \\(tab)") }
        }
    }
}

@main struct MinimalApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}
"""


SCROLL_ACROSS_APP = """import SwiftUI

@main struct AcrossApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 16) {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(0..<12, id: \\.self) { _ in Color.blue.frame(width: 80, height: 44) }
                    }
                }
                .frame(width: 300, height: 44)
                ScrollView(.horizontal) {
                    HStack(spacing: 0) {
                        ForEach(0..<4, id: \\.self) { _ in Color.red.frame(width: 300, height: 100) }
                    }
                }
                .frame(width: 300, height: 100)
            }
        }
    }
}
"""


SCROLL_CROSS_APP = """import SwiftUI
import UIKit

@MainActor func scrollViews(_ view: UIView) -> [UIScrollView] {
    (view as? UIScrollView).map { [$0] } ?? view.subviews.flatMap(scrollViews)
}

@main struct CrossApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 40) {
                ScrollView(.horizontal) { Color.red.frame(width: 800, height: 44) }
                    .frame(width: 300, height: 44)
                Color.blue.frame(width: 300, height: 100).onTapGesture {
                    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
                    for scroll in scenes.flatMap(\\.windows).flatMap(scrollViews) {
                        scroll.setContentOffset(CGPoint(x: 0, y: 10), animated: false)
                    }
                }
            }
        }
    }
}
"""


class LiveSessionTests(unittest.TestCase):
    def launch(self, scratch, source, name="main.swift"):
        package = Path(scratch) / "Minimal App"
        shutil.copytree(HERE / "MinimalApp", package)
        (package / "Package.swift").write_text(MANIFEST)
        sources = package / "Sources/MinimalApp"
        (sources / "main.swift").unlink()
        (sources / name).write_text(source)

        def command(*arguments):
            result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                    capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(result.returncode, 0, result.stderr)
            return json.loads(result.stdout)

        command("build")
        session = package / ".nashi/sessions" / command("run")["session"]
        pid = int((session / "pid").read_text())
        self.addCleanup(os.kill, pid, signal.SIGKILL)
        return command, session, pid

    def client(self, session):
        client = Client(session)
        self.addCleanup(client.close)
        return client

    def shown(self, session, client):
        """The picture once all that `client` sent was carried out: a new client's first one."""
        client.wait_until_read()
        later = Client(session)
        try:
            return later.receive()
        finally:
            later.close()

    def acts(self, session, client):
        """What the app has logged of its gestures, once all that `client` sent was carried out."""
        self.shown(session, client)
        return [line for line in self.logged(session, 0) if line != "busy"]

    @contextlib.contextmanager
    def busy(self, session):
        """Keeps the app's main thread busy while the block sends, and for a second after."""
        def waits():
            return (session / "output.log").read_text().splitlines().count("busy")

        before = waits()
        flag = session / "busy"
        flag.touch()
        try:
            deadline = time.monotonic() + HANG_LIMIT
            while waits() == before:
                self.assertLess(time.monotonic(), deadline, "the app did not get busy")
                time.sleep(0.01)
            yield
            time.sleep(1)
        finally:
            flag.unlink()

    def agree(self, first, second):
        """Takes pictures at both clients until they hold the same one."""
        deadline = time.monotonic() + HANG_LIMIT
        clients = (first, second)
        while first.picture is None or second.picture is None or first.picture != second.picture:
            for client in clients:
                if client.owes_ready:
                    client.ready()
            left = deadline - time.monotonic()
            arrived = select.select([client.socket for client in clients], [], [], max(0, left))[0]
            self.assertTrue(left > 0 and arrived, "the clients see different pictures")
            for client in clients:
                if client.socket in arrived:
                    client.receive()

    def logged(self, session, count):
        """The first `count` lines the app logs, and whatever it logs soon after."""
        deadline = time.monotonic() + HANG_LIMIT
        while len(lines := (session / "output.log").read_text().splitlines()) < count:
            self.assertLess(time.monotonic(), deadline, lines)
            time.sleep(0.05)
        time.sleep(0.5)
        return (session / "output.log").read_text().splitlines()

    def test_a_swipe_drags_a_finger_with_and_without_a_rest_before_it_lifts(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-swipe-") as scratch:
            command, session, _ = self.launch(scratch, SWIPE_APP)

            def offset():
                nodes = [command("tree")]
                for node in nodes:
                    if node["rootFrame"][3] == 77:
                        return 100 - node["rootFrame"][1]
                    nodes.extend(node["children"])
                self.fail("the content's mark is not in the tree")

            self.assertEqual(offset(), 0)

            def logged_after(count, *arguments):
                command("swipe", *arguments)
                return (session / "output.log").read_text().splitlines()[count:]

            # The content has the finger's way from where the drag began, the first of ten steps of 15 and then
            # of 10 points (UIScrollView memo, D-drag4), and stays where it was left, with the rest and without.
            seen = 0
            for end, rest, scrolled in (("201,200", ("--hold", "0.5"), 135), ("201,250", (), 225)):
                self.assertEqual(logged_after(seen, "201,350", end, *rest), [])
                self.assertEqual(offset(), scrolled)

            for hold in (0.5, 0):
                with self.subTest(hold=hold):
                    lines = logged_after(seen, "100,550", "160,580", "--duration", "0.4", "--hold", str(hold))
                    seen += len(lines)
                    touches = [line.split() for line in lines]
                    self.assertEqual([touches[0][:3], touches[-2][:3], touches[-1][:3]],
                                     [["began", "100", "550"], ["moved", "160", "580"], ["ended", "160", "580"]])
                    began, last, ended = (float(touches[i][3]) for i in (0, -2, -1))
                    self.assertAlmostEqual(last - began, 0.4, delta=0.001)
                    self.assertAlmostEqual(ended - last, hold, delta=0.001)

            def refused(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", "swipe", *arguments], cwd=session.parents[2],
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertNotEqual(result.returncode, 0)
                return result.stderr

            self.assertIn("swipe leaves the screen", refused("100,550", "100,874"))
            self.assertIn("swipe leaves the screen", refused("402,550", "100,550"))
            self.assertIn("coordinates must be finite", refused("nan,550", "100,550"))
            self.assertIn("expected x,y coordinates", refused("100", "100,550"))
            self.assertIn("finite positive seconds", refused("100,550", "100,600", "--hold", "-1"))
            self.assertIn("--duration takes at most 60", refused("100,550", "100,600", "--duration", "61"))
            command("lifecycle", "background")
            self.assertIn("app is not in the foreground", refused("100,550", "100,600"))
            self.assertEqual((session / "output.log").read_text().splitlines()[seen:], [])

    def test_pictures_touches_and_keys(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-") as scratch:
            command, session, pid = self.launch(scratch, UIKIT_APP)
            command("tree")
            client = self.client(session)
            client.settle()
            width, height, scale, x, y, _ = client.picture
            self.assertEqual((width, height, scale, x, y), (1206, 2622, 3, 0.0, 0.0))
            self.assertEqual(client.pixel(200, 150), (0, 0, 0, 255))
            self.assertEqual(client.pixel(200, 250), (20, 20, 20, 255))
            self.assertEqual(client.pixel(200, 600), (255, 0, 0, 255))
            second = self.client(session)
            second.settle()
            self.agree(client, second)
            self.assertTrue(second.picture == client.picture, "the clients see different pictures")

            # A drag scrolls: the content takes the touch first and loses it, and no tap follows.
            client.touch(Client.BEGAN, 0, 200, 350)
            # The drag begins here, 10 points on, and the content follows from here.
            client.touch(Client.MOVED, 0, 200, 340)
            client.touch(Client.MOVED, 0, 200, 290)
            client.touch(Client.MOVED, 0, 200, 240)
            client.touch(Client.ENDED, 0, 200, 240)
            client.until(lambda: client.rows() == (20, 40))
            self.agree(client, second)
            self.assertEqual((client.rows(), second.rows()), ((20, 40), (20, 40)))
            expected = ["row2 began 200,350 from 200,350 of 1", "row2 cancelled 200,340 from 200,350 of 1"]
            self.assertEqual(self.logged(session, 2), expected)

            # The content stops at its ends.
            client.touch(Client.BEGAN, 0, 200, 150)
            client.touch(Client.MOVED, 0, 200, 160)
            client.touch(Client.MOVED, 0, 200, 390)
            client.touch(Client.ENDED, 0, 200, 390)
            client.until(lambda: client.rows() == (0, 20))
            expected += ["row1 began 200,150 from 200,150 of 1", "row1 cancelled 200,160 from 200,150 of 1"]
            self.assertEqual(self.logged(session, 4), expected)

            # A finger that stays is a tap.
            client.touch(Client.BEGAN, 0, 200, 150)
            client.touch(Client.ENDED, 0, 200, 150)
            expected += ["row0 began 200,150 from 200,150 of 1", "tapped",
                         "row0 cancelled 200,150 from 200,150 of 1"]
            self.assertEqual(self.logged(session, 7), expected)

            # A finger short of 10 points from where it came down is still a tap; at 10 the content loses it.
            client.touch(Client.BEGAN, 0, 200, 150)
            client.touch(Client.MOVED, 0, 200, 150.3)
            client.touch(Client.MOVED, 0, 200, 159.9)
            client.touch(Client.ENDED, 0, 200, 159.9)
            expected += ["row0 began 200,150 from 200,150 of 1", "row0 moved 200,150 from 200,150 of 1",
                         "row0 moved 200,159 from 200,150 of 1", "tapped",
                         "row0 cancelled 200,159 from 200,150 of 1"]
            self.assertEqual(self.logged(session, len(expected)), expected)
            client.touch(Client.BEGAN, 0, 200, 150)
            client.touch(Client.MOVED, 0, 200, 160)
            client.touch(Client.ENDED, 0, 200, 160)
            expected += ["row0 began 200,150 from 200,150 of 1", "row0 cancelled 200,160 from 200,150 of 1"]
            self.assertEqual(self.logged(session, len(expected)), expected)
            # A finger that set off across a list stays with the content, however far down it goes then.
            client.touch(Client.BEGAN, 0, 200, 150)
            client.touch(Client.MOVED, 0, 230, 150)
            client.touch(Client.MOVED, 0, 230, 250)
            client.touch(Client.CANCELLED, 0, 230, 250)
            expected += ["row0 began 200,150 from 200,150 of 1", "row0 moved 230,150 from 200,150 of 1",
                         "row0 moved 230,250 from 230,150 of 1", "row0 cancelled 230,250 from 230,150 of 1"]
            self.assertEqual(self.logged(session, len(expected)), expected)

            # Several fingers, of one client and of another, are one sequence.
            # Two connections have no order between them: the log shows that one's touches are in.
            client.touch(Client.BEGAN, 0, 100, 550)
            client.touch(Client.BEGAN, 1, 200, 550)
            expected += ["pad began 100,550 from 100,550 of 1", "pad began 200,550 from 200,550 of 2"]
            self.assertEqual(self.logged(session, len(expected)), expected)
            second.touch(Client.BEGAN, 0, 300, 550)
            expected += ["pad began 300,550 from 300,550 of 3"]
            self.assertEqual(self.logged(session, len(expected)), expected)
            client.touch(Client.MOVED, 1, 210, 560)
            client.touch(Client.ENDED, 0, 100, 550)
            client.touch(Client.CANCELLED, 1, 210, 560)
            expected += ["pad moved 210,560 from 200,550 of 3", "pad ended 100,550 from 100,550 of 3",
                         "pad cancelled 210,560 from 200,550 of 2"]
            self.assertEqual(self.logged(session, len(expected)), expected)

            # A client that goes away cancels its finger and no other.
            client.touch(Client.BEGAN, 7, 120, 550)
            expected += ["pad began 120,550 from 120,550 of 2"]
            self.assertEqual(self.logged(session, len(expected)), expected)
            client.close()
            expected += ["pad cancelled 120,550 from 120,550 of 2"]
            self.assertEqual(self.logged(session, len(expected)), expected)
            second.touch(Client.ENDED, 0, 300, 550)
            expected += ["pad ended 300,550 from 300,550 of 1"]
            self.assertEqual(self.logged(session, len(expected)), expected)

            # A view that takes one finger at a time takes no second one.
            second.touch(Client.BEGAN, 0, 100, 690)
            second.touch(Client.BEGAN, 1, 200, 690)
            second.touch(Client.ENDED, 1, 200, 690)
            second.touch(Client.ENDED, 0, 100, 690)
            expected += ["single began 100,690 from 100,690 of 1", "single ended 100,690 from 100,690 of 1"]
            self.assertEqual(self.logged(session, len(expected)), expected)

            # Keys reach the focused input as typed text; keys up type nothing.
            second.key(True, "x")
            second.touch(Client.BEGAN, 0, 100, 460)
            second.touch(Client.ENDED, 0, 100, 460)
            for text in ("a", "é", "\b"):
                second.key(True, text)
                second.key(False, text)
            expected += ["insert a gives a", "insert é gives aé", "delete gives a"]
            self.assertEqual(self.logged(session, len(expected)), expected)

    def test_a_slow_client_does_not_hold_the_app(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-slow-") as scratch:
            command, session, pid = self.launch(scratch, UIKIT_APP)
            command("tree")
            never_reads = self.client(session)
            client = self.client(session)
            client.receive()
            # Nothing more comes until the client asks, whatever changes.
            command("tap", "100,460")
            command("type", "a")
            self.assertFalse(client.arrives(QUIET))
            client.ready()
            self.assertTrue(client.arrives(HANG_LIMIT))
            client.receive()
            client.settle()
            time.sleep(QUIET)
            # With nothing to show, a waiting client costs next to nothing.
            def processor_seconds():
                fields = Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()
                return (int(fields[11]) + int(fields[12])) / os.sysconf("SC_CLK_TCK")

            before = processor_seconds()
            time.sleep(4)
            self.assertLess(processor_seconds() - before, 1)
            # One picture that is never read is still on its way; the app answers as before.
            command("type", "b")
            self.assertIn("insert b gives ab", self.logged(session, 2))
            self.assertEqual(command("tree")["class"], "UIWindow")
            self.assertTrue(never_reads.arrives(0))

    def test_a_picture_goes_out_whole_while_the_app_is_busy(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-busy-") as scratch:
            _, session, _ = self.launch(scratch, SLEEPING_APP)
            client = self.client(session)
            # The picture is far larger than the socket holds, so most of it is still to be sent.
            self.assertTrue(client.arrives(HANG_LIMIT))
            client.touch(client.BEGAN, 0, 100, 100)
            self.assertIn("busy", self.logged(session, 1))
            width, height, *_, data = client.receive()
            self.assertEqual(len(data), width * height * 4)
            self.assertNotIn("free", (session / "output.log").read_text())

    def test_a_message_out_of_order_ends_the_client_and_its_fingers(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-invalid-") as scratch:
            command, session, _ = self.launch(scratch, UIKIT_APP)
            command("tree")
            lines = []
            for message, diagnostic in (
                (struct.pack(">BBBdd", 2, Client.BEGAN, 0, 100, 550), "finger is already down"),
                (struct.pack(">BBBdd", 2, Client.MOVED, 1, 100, 550), "finger is not down"),
                (struct.pack(">BBBdd", 2, Client.MOVED, 0, float("nan"), 550), "invalid touch coordinates"),
                (struct.pack(">BBBdd", 2, Client.MOVED, 0, 100, 1e300), "invalid touch coordinates"),
                (struct.pack(">BBBdd", 2, 9, 0, 100, 550), "unknown touch phase"),
                (struct.pack(">BBH", 3, 3, 1) + b"a", "unknown key action"),
                (struct.pack(">BBH", 3, 1, 0), "invalid key payload"),
                (struct.pack(">BBH", 3, 1, 1) + b"\xff", "invalid key payload"),
                (b"\x09", "unknown live message"),
            ):
                with self.subTest(message=message):
                    client = self.client(session)
                    client.receive()
                    client.touch(Client.BEGAN, 0, 100, 550)
                    client.socket.sendall(message)
                    while (answer := client.receive()) != diagnostic:
                        self.assertNotIsInstance(answer, str)
                        client.ready()
                    self.assertEqual(client.socket.recv(1), b"")
                    lines += ["pad began 100,550 from 100,550 of 1", "pad cancelled 100,550 from 100,550 of 1"]
                    self.assertEqual(self.logged(session, len(lines)), lines)
            # Going to the background cancels the fingers; what follows for them is dropped.
            client = self.client(session)
            client.touch(Client.BEGAN, 0, 100, 550)
            lines += ["pad began 100,550 from 100,550 of 1"]
            self.assertEqual(self.logged(session, len(lines)), lines)
            command("lifecycle", "background")
            lines += ["pad cancelled 100,550 from 100,550 of 1"]
            client.touch(Client.MOVED, 0, 110, 550)
            client.touch(Client.ENDED, 0, 110, 550)
            client.touch(Client.BEGAN, 0, 110, 550)
            client.touch(Client.ENDED, 0, 110, 550)
            client.wait_until_read()
            self.assertEqual(self.logged(session, len(lines)), lines)
            command("lifecycle", "foreground")
            client.touch(Client.BEGAN, 0, 100, 550)
            client.touch(Client.ENDED, 0, 100, 550)
            lines += ["pad began 100,550 from 100,550 of 1", "pad ended 100,550 from 100,550 of 1"]
            self.assertEqual(self.logged(session, len(lines)), lines)

    def test_the_clock_runs_under_a_finger_and_stands_under_it_in_manual_mode(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-held-") as scratch:
            command, session, _ = self.launch(scratch, HELD_APP)
            command("tree")
            client = self.client(session)
            client.receive()

            def times(lines):
                return [float(line.split()[1]) for line in lines if line != "fired"]

            before = time.monotonic()
            client.touch(Client.BEGAN, 0, 200, 300)
            # The finger is lifted only after the timer has been read to have fired.
            self.assertEqual(self.logged(session, 2)[1], "fired")
            time.sleep(1.5)
            client.touch(Client.ENDED, 0, 200, 300)
            lines = self.logged(session, 3)
            most = time.monotonic() - before
            began, ended = times(lines)
            # The timer's half second and the second and a half after it, and no more than the machine took.
            self.assertGreaterEqual(ended - began, 2.0)
            self.assertLessEqual(ended - began, most)

            command("clock", "mode", "manual")
            client.touch(Client.BEGAN, 0, 200, 300)
            self.logged(session, 4)
            time.sleep(1.5)
            client.touch(Client.ENDED, 0, 200, 300)
            lines = self.logged(session, 5)[3:]
            self.assertEqual([line.split()[0] for line in lines], ["began", "ended"])
            began, ended = times(lines)
            self.assertEqual(ended, began)
            # The timer of that finger is still waited for.
            command("clock", "advance", "0.5")
            self.assertEqual(self.logged(session, 6)[5:], ["fired"])

    def test_a_page_with_two_rows_across_holds_one_mark_in_each(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-across-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_ACROSS_APP, name="AcrossApp.swift")
            client = self.client(session)
            client.settle()

            def marks():
                """The frames in the window of the public views inside the two rows, from the top."""
                def walk(node, inside):
                    across = inside or node["frame"][2:] in ([300, 44], [300, 100])
                    found = [node["rootFrame"]] if across and node["class"] != "<private>" else []
                    for child in node["children"]:
                        found += walk(child, across)
                    return found

                return walk(command("tree"), False)

            def alphas():
                """The alpha of each indicator, the private view that holds a mark."""
                def walk(node):
                    found = [node["alpha"]] if node["frame"][3] == 3 and node["class"] == "<private>" else []
                    for child in node["children"]:
                        found += walk(child)
                    return found

                return walk(command("tree"))

            # Until a row has moved, its indicator is 7 points long at the trailing end, as Tests/SwipeApp shows
            # on the simulator; the content view is not a public one.
            top, lower = marks()
            self.assertEqual((top[2:], lower[2:]), ([7, 3], [7, 3]))
            self.assertEqual((top[0], lower[0]), (341, 341))
            client.touch(Client.BEGAN, 0, 300, top[1] - 20)
            for x in range(270, 90, -30):
                client.touch(Client.MOVED, 0, x, top[1] - 20)
            client.wait_until_read()
            client.settle()
            self.assertEqual(alphas(), [1, 0])
            client.touch(Client.ENDED, 0, 100, top[1] - 20)
            client.wait_until_read()
            client.settle()
            self.assertEqual(alphas(), [0, 0])
            moved, still = marks()
            # 300 of 1048 points show, on a track of 294.
            self.assertEqual(moved[2:], [84, 3])
            self.assertGreater(moved[0], 51 + 3)
            self.assertEqual(still, lower)

    def test_a_finger_moves_a_scroll_view_only_along_its_axis(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-cross-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_CROSS_APP, name="CrossApp.swift")
            client = self.client(session)
            client.settle()

            def row(node):
                if node["frame"][2:] == [300, 44] and node["bounds"][2:] == [300, 44]:
                    yield node
                for child in node["children"]:
                    yield from row(child)

            def scrolled():
                """The row's frame in the window and its offset."""
                found = list(row(command("tree")))[-1]
                return found["rootFrame"], found["bounds"][:2]

            frame, offset = scrolled()
            self.assertEqual(offset, [0, 0])
            y = frame[1] + 22
            # The square below the row sets its offset across.
            client.touch(Client.BEGAN, 0, 200, frame[1] + 134)
            client.touch(Client.ENDED, 0, 200, frame[1] + 134)
            client.wait_until_read()
            client.settle()
            self.assertEqual(scrolled()[1], [0, 10])
            client.touch(Client.BEGAN, 0, 300, y)
            client.touch(Client.MOVED, 0, 290, y + 2)
            for step in range(1, 7):
                client.touch(Client.MOVED, 0, 290 - 25 * step, y + 2 + 5 * step)
            client.touch(Client.ENDED, 0, 140, y + 32)
            client.wait_until_read()
            client.settle()
            self.assertEqual(scrolled()[1], [150, 10])

    def test_the_picture_of_a_scroll_view_holds_each_of_its_parts(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-scroll-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_APP, name="ScrollApp.swift")
            client = self.client(session)
            client.settle()
            red, green, blue = (255, 0, 0, 255), (0, 255, 0, 255), (0, 0, 255, 255)

            def inked(left, top, width, height, ground):
                """Whether something other than its ground is drawn in the rectangle: a text's glyphs."""
                return any(client.pixel(x, y) != ground
                           for x in range(left, left + width) for y in range(top, top + height))

            def indicator(y):
                """Whether a mark darker than what it lies on stands at the trailing edge, at this height."""
                return sum(client.pixel(397.5, y)[:3]) < sum(client.pixel(393, y)[:3]) - 40

            # At rest: the header at the safe area's top, the first row below it, the footer above the bottom inset.
            self.assertEqual((client.pixel(300, 92), client.pixel(300, 172), client.pixel(300, 810)), (blue, red, green))
            self.assertTrue(inked(0, 70, 110, 44, blue), "the header's text")
            self.assertTrue(inked(0, 150, 90, 40, red), "the first row's text")
            self.assertTrue(inked(0, 790, 110, 44, green), "the footer's text")
            self.assertFalse(any(indicator(y) for y in range(70, 770, 4)))
            client.touch(Client.BEGAN, 0, 200, 600)
            for y in range(560, 310, -30):
                client.touch(Client.MOVED, 0, 200, y)
            client.until(lambda: indicator(300))
            client.settle()
            # The rows moved by 280 points; the header and the footer kept their places over them.
            self.assertEqual((client.pixel(300, 92), client.pixel(300, 172), client.pixel(300, 810)), (blue, red, green))
            self.assertTrue(inked(0, 70, 110, 44, blue), "the pinned header's text")
            self.assertTrue(inked(0, 790, 110, 44, green), "the pinned footer's text")
            # The indicator stands as far down its track as the content has moved, and is as long as what shows of it.
            self.assertEqual([indicator(y) for y in (90, 300, 750)], [False, True, False])
            # It is gone once the finger lifts, and the content stays.
            client.touch(Client.ENDED, 0, 200, 320)
            client.until(lambda: not any(indicator(y) for y in range(70, 770, 4)))
            self.assertEqual((client.pixel(300, 92), client.pixel(300, 810)), (blue, green))
            # On its side, the screen's ground reaches the screen's edges beside the content.
            command("set", "orientation", "landscape")
            client.until(lambda: client.picture[0] > client.picture[1])
            client.settle()
            width, height, scale = client.picture[:3]
            across, down = width // scale, height // scale
            yellow = (255, 255, 0, 255)
            for x, y in ((1, 1), (across - 2, 1), (1, down - 2), (across - 2, down - 2)):
                self.assertEqual(client.pixel(x, y), yellow, (x, y))

            def scrolled(node):
                """The root frames of the views that have scrolled their content up or down."""
                found = [node["rootFrame"]] if node["bounds"][1] else []
                for child in node["children"]:
                    found += scrolled(child)
                return found

            # The scroll view itself covers the screen, so its content passes under every edge of the safe area.
            self.assertEqual(scrolled(command("tree")), [[0.0, 0.0, across, down]])

    def test_the_picture_of_a_scroll_view_in_a_stack_holds_each_of_its_parts(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-rows-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_ROWS_APP, name="ScrollRowsApp.swift")
            client = self.client(session)
            client.settle()
            red, green, blue = (255, 0, 0, 255), (0, 255, 0, 255), (0, 0, 255, 255)
            white = (255, 255, 255, 255)

            def inked(left, top, width, height, ground):
                return any(client.pixel(x, y) != ground
                           for x in range(left, left + width) for y in range(top, top + height))

            def drag(start, end):
                """Moves a finger from `start` to `end` and leaves it there."""
                client.touch(Client.BEGAN, 0, *start)
                for step in range(1, 7):
                    client.touch(Client.MOVED, 0, *(a + (b - a) * step / 6 for a, b in zip(start, end)))

            def darker(x, y, beside_x, beside_y):
                """Whether an indicator darkens the pixel against its ground a few points away."""
                return sum(client.pixel(x, y)[:3]) < sum(client.pixel(beside_x, beside_y)[:3]) - 40

            def along_bottom(x):
                return darker(x, 263.5, x, 259)

            def along_side(y):
                return darker(397.5, y, 392, y)

            # The large title the scroll view draws, and the horizontal stack's pinned views and rows.
            self.assertTrue(inked(16, 116, 100, 45, white), "the large title")
            self.assertEqual((client.pixel(8, 178), client.pixel(394, 178), client.pixel(200, 178)), (blue, green, red))
            self.assertTrue(inked(10, 196, 40, 44, blue), "the header's text")
            self.assertTrue(inked(352, 196, 40, 44, green), "the footer's text")
            self.assertTrue(inked(60, 196, 100, 44, red), "a row's text")
            # A switch is one row; the rows of a modified ForEach take the stack's spacing and alignment.
            self.assertTrue(inked(16, 270, 70, 46, white), "the switch's label")
            self.assertTrue(inked(320, 270, 82, 46, white), "the switch")
            self.assertEqual([client.pixel(25, y) for y in (320, 356, 360, 396, 400)], [red] * 5)
            self.assertEqual((client.pixel(10, 340), client.pixel(230, 340)), (white, white))
            # A sideways stack far below what shows builds what its own scroll view holds, as recorded.
            self.assertEqual((session / "output.log").read_text().count("far"), 1)
            # A tap still finds a row, and a drag still finds the scroll view, in a navigation stack.
            client.touch(Client.BEGAN, 0, 100, 340)
            client.touch(Client.ENDED, 0, 100, 340)
            client.wait_until_read()
            client.settle()
            self.assertEqual((session / "output.log").read_text().count("row"), 1)
            # A drag along the horizontal stack moves its rows under the pinned views and shows its indicator.
            self.assertFalse(along_bottom(80))
            drag((300, 218), (100, 218))
            client.until(lambda: along_bottom(80))
            client.settle()
            self.assertEqual((client.pixel(8, 178), client.pixel(394, 178)), (blue, green))
            self.assertFalse(along_bottom(350))
            client.touch(Client.ENDED, 0, 100, 218)
            client.until(lambda: not along_bottom(80))
            # A drag up collapses the title into the bar and shows the vertical indicator near the top.
            drag((300, 700), (300, 500))
            client.until(lambda: along_side(300))
            client.settle()
            self.assertTrue(inked(171, 70, 60, 30, client.pixel(100, 84)), "the title in the bar")
            self.assertTrue(along_side(300))
            self.assertFalse(along_side(800))
            client.touch(Client.ENDED, 0, 300, 500)
            client.until(lambda: not along_side(300))

    def test_a_scroll_to_a_row_of_a_lazy_section_from_on_appear_is_drawn(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-sections-") as scratch:
            command, session, _ = self.launch(scratch, SECTIONS_APP, name="SectionsApp.swift")
            client = self.client(session)
            client.settle()
            red, green, blue = (255, 0, 0, 255), (0, 255, 0, 255), (0, 0, 255, 255)
            # As recorded (scroll_to_section_row_from_on_appear), the target's middle is half the screen's 874
            # points below the safe area's top at 62: its 56 points stand at 471 to 527. Above it are three rows
            # of its section and then the section's header, 263 to 303.
            self.assertEqual([client.pixel(200, y) for y in (470, 472, 526, 528)], [red, green, green, red])
            self.assertEqual([client.pixel(200, y) for y in (262, 264, 302, 304)], [red, blue, blue, red])

    def test_a_scroll_into_lazy_sections_with_rows_of_different_widths_comes_to_rest(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-shelf-") as scratch:
            _, session, pid = self.launch(scratch, SHELF_APP, name="ShelfApp.swift")
            client = self.client(session)
            client.settle()

            def processor_seconds():
                fields = Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()
                return (int(fields[11]) + int(fields[12])) / os.sysconf("SC_CLK_TCK")

            # Several times what the start takes on a loaded machine.
            started = processor_seconds()
            self.assertLess(started, 60)
            time.sleep(4)
            self.assertLess(processor_seconds() - started, 1)
            # As recorded (scroll_to_section_rows_of_different_widths), the target, "Coffees number 4", stands at
            # 423 to 479, in the middle of what no inset covers: its brown circle and those of the three rows
            # before it, 56 points apart.
            circles = [client.pixel(37, y) for y in (451, 395, 339, 283)]
            for red, green, blue, _ in circles:
                self.assertTrue(red > green + 25 and green > blue + 15, circles)
            # Above them the section's header, its title from x 20, and above that the last row of "Teas".
            title = [client.pixel(x, y) for x in range(20, 90) for y in range(222, 249)]
            self.assertGreater(sum(sum(pixel[:3]) < 100 for pixel in title), 40)
            red, green, blue, _ = client.pixel(37, 188)
            self.assertTrue(green > red + 60 and green > blue + 60, (red, green, blue))
            # The header of "Teas", whose first rows are above the screen, is pinned at the safe area's top.
            pinned = [client.pixel(x, y) for x in range(20, 60) for y in range(70, 96)]
            self.assertGreater(sum(sum(pixel[:3]) < 100 for pixel in pinned), 40)

    def fields_app(self, scratch, source=None):
        """The app of FIELDS_APP, or one made of its fields, with what its tests do to it."""
        command, session, _ = self.launch(scratch, source or FIELDS_APP, name="FieldsApp.swift")
        command("tree")
        seen = 0

        def expect(*lines):
            nonlocal seen
            got = self.logged(session, seen + len(lines))[seen:]
            self.assertEqual(got, list(lines))
            seen += len(got)

        def tap(x, y):
            command("tap", f"{x},{y}")

        def takes_nothing():
            result = subprocess.run([REPOSITORY / "nashi", "type", "z", "--json"],
                                    cwd=Path(scratch) / "Minimal App", capture_output=True, text=True,
                                    timeout=HANG_LIMIT)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("session has no text input provider", result.stdout + result.stderr)

        def next_case(number):
            tap(385, 451)
            expect(f"case {number}")

        # `down` is where the three fields stand, `up` where they stand while the keyboard is up.
        # With `focus`, where a button writes the focus state, the state is written both ways.
        def fields(name, down, up=None, focus=None):
            one = down[0]
            _, many, secret = up or down
            tap(100, one)
            command("type", "a")
            expect(f"{name} focus 1", f"{name} one a")
            tap(100, many)
            command("type", "b")
            expect(f"{name} focus 2", f"{name} many b")
            tap(100, secret)
            command("type", "c")
            expect(f"{name} focus 3", f"{name} secret c")
            command("type", "\n")
            expect(f"{name} submit c", f"{name} focus 0")
            tap(100, one)
            command("type", "\n")
            expect(f"{name} focus 1", f"{name} submit a", f"{name} focus 0")
            if focus is None:
                return
            takes_nothing()
            tap(*focus)
            expect(f"{name} focus 1")
            command("type", "d")
            expect(f"{name} one ad")
            tap(100, secret)
            command("type", "0")
            expect(f"{name} focus 3", f"{name} secret c0", f"{name} focus 0")
            takes_nothing()

        return command, expect, tap, takes_nothing, next_case, fields

    # Where the fields stand: in a list or a form, and in a plain stack under the bar.
    ROWS, PLAIN = (123, 174, 227), (73, 102, 132)

    def test_text_fields_in_a_navigation_stack_take_taps_and_text(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-fields-") as scratch:
            *_, next_case, fields = self.fields_app(scratch)
            bottom, above_keyboard = (770, 799, 830), (469, 498, 529)
            fields("root", self.PLAIN, focus=(20, 451))
            next_case(1)
            fields("inset", bottom, above_keyboard)
            next_case(2)
            fields("under", bottom, above_keyboard)
            next_case(3)
            fields("list", self.ROWS)
            next_case(4)
            fields("form", self.ROWS)
            next_case(5)
            fields("scroll", self.PLAIN)

    def test_text_fields_of_other_screens_of_a_navigation_stack(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-screens-") as scratch:
            command, expect, tap, takes_nothing, next_case, fields = self.fields_app(scratch)
            for number in range(1, 7):
                next_case(number)

            # A push takes the focus from the covered page, which takes nothing where its field was.
            tap(100, 404)
            command("type", "u")
            expect("below u")
            tap(201, 73)
            takes_nothing()
            tap(100, 404)
            takes_nothing()
            pushed = (127, 156, 186)
            fields("pushed", pushed, focus=(20, 451))
            tap(100, pushed[0])
            command("type", "e")
            expect("pushed focus 1", "pushed one ade")
            # Back, with the field focused.
            tap(38, 84)
            takes_nothing()

            # Nor does a tab that is not shown.
            next_case(7)
            tap(100, self.ROWS[2])
            takes_nothing()
            fields("first", self.PLAIN)
            tap(244, 838)
            tap(100, self.PLAIN[0])
            takes_nothing()
            fields("second", self.ROWS)
            tap(158, 838)

            next_case(8)
            tap(201, 73)
            # A sheet's content moves up after its first picture: the first tap settles it.
            tap(100, 185)
            command("type", "\n")
            expect("sheet focus 1", "sheet submit ", "sheet focus 0")
            fields("sheet", self.ROWS, focus=(50, 280))
            tap(100, self.ROWS[2])
            command("type", "!")
            expect("sheet focus 3", "sheet secret c0!", "sheet focus 0")
            tap(201, 95)
            fields("cover", self.ROWS)
            tap(100, self.ROWS[2])
            command("type", "!")
            expect("cover focus 3", "cover secret c!", "cover focus 0")

            next_case(9)
            tap(200, 822)
            command("type", "a")
            expect("search a")

    def fields_and_search_of_every_place(self, container):
        """The fields and the search field of a `container` in each screen a navigation stack can be in."""
        with tempfile.TemporaryDirectory(prefix="nashi-live-places-") as scratch:
            source = PLACES_APP.replace("inForm", "true" if container == "Form" else "false")
            command, expect, tap, _, _, fields = self.fields_app(scratch, source)
            rows, lower = (177, 228, 281), (193, 244, 297)

            def place(number, name, at, search=822):
                fields(name, at)
                tap(200, search)
                command("type", "q")
                expect(f"{name} search q")
                if number < 5:
                    # The next case's button stands higher while the keyboard is up.
                    tap(385, 301)
                    expect(f"case {number}")

            place(1, "root", rows)
            tap(201, 73)
            place(2, "pushed", rows)
            tap(244, 838)
            place(3, "tab", rows, search=773)
            tap(201, 73)
            # A sheet's content moves up after its first picture: the first tap settles it.
            tap(100, lower[0] + 62)
            command("type", "\n")
            expect("sheet focus 1", "sheet submit ", "sheet focus 0")
            place(4, "sheet", lower)
            tap(201, 73)
            place(5, "cover", rows)

    def test_text_and_search_fields_of_a_list_in_every_screen(self):
        self.fields_and_search_of_every_place("List")

    def test_text_and_search_fields_of_a_form_in_every_screen(self):
        self.fields_and_search_of_every_place("Form")

    def test_the_tab_bar_and_the_bottom_bar_take_the_touches_over_fields(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-bars-") as scratch:
            command, expect, tap, takes_nothing, _, _ = self.fields_app(scratch, BARS_APP)
            # A field above the bar takes the tap; one that lies under the second tab's item does not.
            tap(201, 747)
            command("type", "a")
            expect("first 12 a")
            command("type", "\n")
            tap(244, 845)
            expect("tab 1")
            takes_nothing()
            tap(201, 427)
            # The field under the bottom bar takes nothing, and its button runs.
            tap(201, 808)
            takes_nothing()
            tap(201, 747)
            command("type", "b")
            expect("under 12 b")
            command("type", "\n")
            tap(201, 822)
            expect("bar")

    def test_a_search_field_over_a_scroll_view_takes_the_touch(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-search-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_SEARCH_APP, name="ScrollSearchApp.swift")
            client = self.client(session)
            client.settle()

            # The field of a phone's screen stands at the bottom, over the rows the scroll view shows.
            client.touch(Client.BEGAN, 0, 200, 822)
            client.touch(Client.ENDED, 0, 200, 822)
            client.wait_until_read()
            client.settle()
            client.key(True, "a")
            client.key(False, "a")
            self.assertEqual(self.logged(session, 1), ["a"])

    def test_a_button_scrolls_a_position_to_a_y_offset(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-to-y-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_TO_Y_APP, name="ScrollToYApp.swift")
            client = self.client(session)
            client.settle()
            red, green = (255, 0, 0, 255), (0, 255, 0, 255)

            def lines():
                return (session / "output.log").read_text().splitlines()

            # The first layout may report before the insets are in; the view rests at the start.
            self.assertEqual(lines()[-1:], ["y 0"])
            before = len(lines())
            client.touch(Client.BEGAN, 0, 200, 810)
            client.touch(Client.ENDED, 0, 200, 810)
            # 420 points down the content, the fourth green row starts 80 under the safe area's top.
            client.until(lambda: "y 420" in lines() and client.pixel(20, 100) == red)
            client.settle()
            self.assertEqual(lines()[before:], ["y 420"])
            self.assertEqual([client.pixel(20, y) for y in (141, 143)], [red, green])

    def test_a_drag_and_the_binding_move_a_scroll_view_and_its_picture(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-position-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_POSITION_APP, name="ScrollPositionApp.swift")
            client = self.client(session)
            client.settle()
            red, green, blue = (255, 0, 0, 255), (0, 255, 0, 255), (0, 0, 255, 255)

            def rows():
                """The ground of the four first places of a row, and whether each has its text in the middle."""
                grounds, texts = [], []
                for place in range(4):
                    ground = client.pixel(20, 112 + 100 * place)
                    grounds.append(ground)
                    texts.append(any(client.pixel(x, y) != ground for x in range(176, 226)
                                     for y in range(104 + 100 * place, 120 + 100 * place)))
                return grounds, texts

            def lines():
                return (session / "output.log").read_text().splitlines()

            # The rows stand from the safe area's top, and the button below the scroll view.
            self.assertEqual(rows(), ([red, green, red, green], [True] * 4))
            self.assertEqual(client.pixel(20, 800), blue)
            self.assertEqual(lines(), ["idle>idle", "past false"])
            # Up by 300 points: the fourth row is at the top, and the binding and the callbacks are told.
            client.touch(Client.BEGAN, 0, 200, 600)
            # The drag begins 10 points on, and the content follows from there.
            for y in (590, *range(540, 240, -50)):
                client.touch(Client.MOVED, 0, 200, y)
            client.touch(Client.ENDED, 0, 200, 290)
            client.until(lambda: "interacting>idle" in lines() and rows() == ([green, red, green, red], [True] * 4))
            dragged = lines()[2:]
            self.assertEqual([line for line in dragged if ">" in line],
                             ["idle>interacting", "interacting>idle"])
            self.assertEqual([line for line in dragged if line.startswith("past")], ["past true"])
            # However many moves one pass takes in, the last view reported is the fourth.
            self.assertEqual([line for line in dragged if line.startswith("at ")][-1:], ["at 3 true"])
            # Further on to the end of the content, which grows there.
            for _ in range(2):
                client.touch(Client.BEGAN, 0, 200, 700)
                client.touch(Client.MOVED, 0, 200, 690)
                client.touch(Client.MOVED, 0, 200, 490)
                client.touch(Client.MOVED, 0, 200, 90)
                client.touch(Client.ENDED, 0, 200, 90)
                client.settle()
            client.until(lambda: "grown 30" in lines())
            client.settle()
            # The binding takes it back to the start, with no animation and so no phase.
            before = len(lines())
            client.touch(Client.BEGAN, 0, 200, 810)
            client.touch(Client.ENDED, 0, 200, 810)
            client.until(lambda: "past false" in lines()[before:] and rows() == ([red, green, red, green], [True] * 4))
            client.settle()
            self.assertEqual(sorted(lines()[before:]), ["at 0 false", "past false"])

    def test_a_lifted_finger_aligns_the_views_and_a_drag_dismisses_the_keyboard_by_its_mode(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-lift-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_LIFT_APP, name="ScrollLiftApp.swift")
            client = self.client(session)
            client.settle()
            red, green = (255, 0, 0, 255), (0, 255, 0, 255)

            def lines():
                return (session / "output.log").read_text().splitlines()

            def drag(start, end):
                client.touch(Client.BEGAN, 0, 200, start)
                begun = math.copysign(10, end - start)
                client.touch(Client.MOVED, 0, 200, start + begun)
                for step in range(1, 4):
                    client.touch(Client.MOVED, 0, 200, start + begun + (end - start) * step / 3)
                client.touch(Client.ENDED, 0, 200, end + begun)
                client.settle()

            client.until(lambda: "focused true" in lines())
            client.settle()
            # 270 points up end on the fourth row's edge, 300 points on, and the keyboard stays.
            drag(450, 180)
            client.until(lambda: client.pixel(20, 170) == green)
            client.settle()
            self.assertEqual([client.pixel(20, y) for y in (164, 260, 264, 360)], [green, green, red, red])
            self.assertEqual(lines(), ["focused true"])
            client.touch(Client.BEGAN, 0, 200, 130)
            client.touch(Client.ENDED, 0, 200, 130)
            client.settle()
            drag(400, 280)
            client.until(lambda: "focused false" in lines())
            self.assertEqual(lines(), ["focused true", "focused false"])

    def test_drags_report_the_ids_of_the_target_layout_in_order(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-ids-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_ID_APP, name="ScrollIDApp.swift")
            client = self.client(session)
            client.settle()

            def lines():
                return (session / "output.log").read_text().splitlines()

            # The blue header is outside the target layout: after 40 points it is nearest the top, and the
            # first row is reported. Then the second and the fifth.
            for count, (end, expected) in enumerate(((560, "at 0"), (400, "at 1"), (300, "at 4")), 1):
                client.touch(Client.BEGAN, 0, 200, 600)
                client.touch(Client.MOVED, 0, 200, 590)
                client.touch(Client.MOVED, 0, 200, end - 10)
                client.touch(Client.ENDED, 0, 200, end - 10)
                client.until(lambda: len(lines()) >= count)
                client.settle()
                self.assertEqual(lines()[-1], expected)
            self.assertEqual(lines(), ["at 0", "at 1", "at 4"])

    def test_a_reader_and_rows_that_leave_move_a_lazy_stack_a_finger_has_moved(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-change-") as scratch:
            command, session, _ = self.launch(scratch, SCROLL_ROWS_CHANGE_APP, name="ScrollRowsChangeApp.swift")
            client = self.client(session)
            client.settle()

            def lines(start):
                return [line for line in (session / "output.log").read_text().splitlines() if line.startswith(start)]

            def drag(end):
                client.touch(Client.BEGAN, 0, 200, 800)
                client.touch(Client.MOVED, 0, 200, 790)
                for step in range(1, 4):
                    client.touch(Client.MOVED, 0, 200, 790 + (end - 800) * step / 3)
                client.touch(Client.ENDED, 0, 200, end - 10)
                client.settle()

            def tap(x):
                client.touch(Client.BEGAN, 0, x, 92)
                client.touch(Client.ENDED, 0, x, 92)

            # With no target layout there is no view to report, and the position is the user's once.
            drag(500)
            client.until(lambda: lines("y ")[-1:] == ["y 300"])
            self.assertEqual(lines("user "), ["user true"])
            # The reader's scroll holds in the update that also adds a row.
            tap(100)
            client.until(lambda: lines("y ")[-1:] == ["y 0"])
            # At the end, a row that leaves above takes its height off the offset once.
            for _ in range(6):
                drag(200)
            client.until(lambda: lines("y ")[-1:] == ["y 2382"])
            client.settle()
            tap(300)
            # The content stays where it was on the screen, so no new picture need follow.
            client.wait_until_read()
            client.settle()
            self.assertEqual(lines("y ")[-1], "y 2282")

    def test_a_drag_scrolls_a_list(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-list-") as scratch:
            command, session, _ = self.launch(scratch, LIST_APP, name="ListApp.swift")

            def offsets(node):
                """The vertical bounds origins of the views that have one, and the root frames of the rows."""
                found = [node["bounds"][1]] if node["bounds"][1] else []
                for child in node["children"]:
                    found += offsets(child)
                return found

            def scrolled_to(offset):
                deadline = time.monotonic() + HANG_LIMIT
                while (found := offsets(command("tree"))) != [offset]:
                    self.assertLess(time.monotonic(), deadline, found)

            client = self.client(session)
            first = client.receive()
            scrolled_to(-62.0)
            # A finger that stays presses the row under it.
            client.touch(Client.BEGAN, 0, 45, 123)
            client.touch(Client.MOVED, 0, 45, 123.3)
            client.touch(Client.ENDED, 0, 45, 123.3)
            self.assertEqual(self.logged(session, 1), ["pressed 0"])
            client.touch(Client.BEGAN, 0, 45, 591)
            for y in (581, *range(541, 180, -40)):
                client.touch(Client.MOVED, 0, 45, y)
            client.touch(Client.ENDED, 0, 45, 181)
            scrolled_to(338.0)
            client.until(lambda: client.picture[5] != first[5])
            self.assertEqual(self.logged(session, 1), ["pressed 0"])
            # The row that came up to the place of the first is the one a finger finds there now.
            client.touch(Client.BEGAN, 0, 45, 139)
            client.touch(Client.ENDED, 0, 45, 139)
            self.assertEqual(self.logged(session, 2), ["pressed 0", "pressed 8"])

    def test_a_rows_background_outlasts_the_modifiers_and_containers_around_it(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-kept-row-") as scratch:
            command, session, _ = self.launch(scratch, KEPT_ROW_APP, name="KeptRowApp.swift")
            client = self.client(session)
            client.receive()
            client.settle()
            yellow, red, white = (255, 255, 0, 255), (255, 0, 0, 255), (255, 255, 255, 255)
            # Rows of 70 points from 97 down, each sampled clear of its content and separators.
            self.assertEqual([client.pixel(300, 107 + 70 * row) for row in range(7)],
                             [yellow, yellow, red, red, red, red, white])

    def test_a_styled_list_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-styled-list-") as scratch:
            command, session, _ = self.launch(scratch, STYLED_LIST_APP, name="StyledListApp.swift")
            client = self.client(session)
            client.receive()
            client.settle()
            green, white, blue = (0, 255, 0, 255), (255, 255, 255, 255), (0, 0, 255, 255)
            yellow, red = (255, 255, 0, 255), (255, 0, 0, 255)

            def inked(left, top, right, bottom, ground):
                return sum(sum(abs(a - b) for a, b in zip(client.pixel(x, y), ground)) > 120
                           for x in range(left, right) for y in range(top, bottom))

            # Beside the cards and between the sections the list's own background is gone.
            self.assertEqual(client.pixel(10, 137), green)
            self.assertEqual(client.pixel(200, 285), green)
            self.assertEqual((client.pixel(29, 137), client.pixel(31, 137)), (green, white))
            self.assertEqual((client.pixel(371, 137), client.pixel(373, 137)), (white, green))
            # The header, the first row, its tinted separator, the second row and the footer.
            self.assertGreater(inked(46, 72, 140, 92, green), 20)
            self.assertEqual((client.pixel(47, 137), client.pixel(108, 137)), (blue, white))
            self.assertEqual(client.pixel(200, 171.5), red)
            self.assertEqual(client.pixel(200, 207), yellow)
            self.assertEqual((client.pixel(68, 207), client.pixel(72, 207)), (yellow, blue))
            self.assertGreater(inked(46, 250, 140, 270, green), 20)
            # The rows that can be deleted and moved show their names.
            for top in (308, 378, 448):
                self.assertGreater(inked(46, top, 100, top + 40, white), 10)

            # A swipe toward the leading edge leaves the delete button and its title.
            client.touch(Client.BEGAN, 0, 300, 328, at=0)
            for x, at in ((270, 0.05), (240, 0.1), (210, 0.15)):
                client.touch(Client.MOVED, 0, x, 328, at=at)
            client.touch(Client.ENDED, 0, 210, 328, at=0.2)
            client.picture = self.shown(session, client)
            button = client.pixel(302, 300)
            self.assertLess(button[1], 100, self.logged(session, 0))
            self.assertGreater(button[0], 200)
            self.assertLess(max(button[1], button[2]), 100)
            self.assertGreater(inked(312, 315, 360, 342, button), 20)
            self.assertEqual(self.logged(session, 0), [])
            client.tap(335, 328, at=1)
            self.assertEqual(self.acts(session, client), ["delete [0]"])
            client.picture = self.shown(session, client)
            self.assertEqual(client.pixel(302, 300), white)

            # A row that is held and carried down moves.
            client.touch(Client.BEGAN, 0, 200, 328, at=2)
            for y in (350, 380, 400):
                client.touch(Client.MOVED, 0, 200, y, at=3)
            # The row under the finger is drawn where the finger took it, over the row that is there.
            client.picture = self.shown(session, client)
            self.assertEqual(client.pixel(302, 300), green, self.logged(session, 0))
            self.assertGreater(inked(46, 380, 100, 420, white), 10)
            client.touch(Client.ENDED, 0, 200, 400, at=3.1)
            self.assertEqual(self.acts(session, client), ["delete [0]", "move [0] 2"])

    def test_a_busy_app_takes_a_gesture_for_what_the_client_made(self):
        with tempfile.TemporaryDirectory(prefix="nashi-live-busy-") as scratch:
            command, session, _ = self.launch(scratch, BUSY_APP, name="StyledListApp.swift")
            first = self.client(session)
            first.receive()
            first.settle()
            expected = []

            # Each gesture has a client of its own, whose times start where it likes.
            with self.subTest("a row held a second and carried, all read at once"):
                client = self.client(session)
                with self.busy(session):
                    client.touch(Client.BEGAN, 0, 200, 328, at=100)
                    for y in (350, 380, 400):
                        client.touch(Client.MOVED, 0, 200, y, at=101)
                    client.touch(Client.ENDED, 0, 200, 400, at=101.1)
                expected.append("move [0] 2")
                self.assertEqual(self.acts(session, client), expected)

            with self.subTest("a swipe whose moves are read a second late"):
                client = self.client(session)
                client.touch(Client.BEGAN, 0, 300, 328, at=200)
                client.wait_until_read()
                with self.busy(session):
                    for x, at in ((270, 200.05), (240, 200.1), (210, 200.15)):
                        client.touch(Client.MOVED, 0, x, 328, at=at)
                    client.touch(Client.ENDED, 0, 210, 328, at=200.2)
                client.picture = self.shown(session, client)
                self.assertLess(client.pixel(302, 300)[1], 100, self.logged(session, 0))
                client.tap(335, 328, at=201)
                expected.append("delete [0]")
                self.assertEqual(self.acts(session, client), expected)

            with self.subTest("a double tap whose second tap is read a second late"):
                client = self.client(session)
                client.tap(75, 137, at=300)
                client.wait_until_read()
                with self.busy(session):
                    client.tap(75, 137, at=300.15)
                expected.append("double tap")
                self.assertEqual(self.acts(session, client), expected)

            with self.subTest("two single taps read at once"):
                client = self.client(session)
                with self.busy(session):
                    client.tap(75, 137, at=400)
                    client.tap(75, 137, at=401)
                    client.tap(90, 207, at=402)
                    client.tap(90, 207, at=403)
                expected += ["single tap", "single tap"]
                self.assertEqual(self.acts(session, client), expected)

if __name__ == "__main__":
    unittest.main()
