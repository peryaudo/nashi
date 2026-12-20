# SPDX-License-Identifier: Apache-2.0
"""CLI tests for the ADR-0131 usage condition as read by ADR-0142."""
import hashlib
import json
import os
from pathlib import Path
import resource
import runpy
import subprocess
import sys
import tempfile
import unittest

TOOL = Path(__file__).resolve().parents[1] / "coverage"
PROBE = "Kit/Main/compile"
TARGETS = "conformance/TARGET_AREAS.txt"
# Processor seconds each process of a command may use. Wall clock would measure the machine's load.
CPU_SECONDS = 600


def run(command):
    def bound():
        _, hard = resource.getrlimit(resource.RLIMIT_CPU)
        limit = CPU_SECONDS if hard == resource.RLIM_INFINITY else min(CPU_SECONDS, hard)
        resource.setrlimit(resource.RLIMIT_CPU, (limit, limit))
    return subprocess.run(command, capture_output=True, text=True, preexec_fn=bound)


def symbol(name, kind, **changes):
    return dict({"name": name, "kind": kind, "deprecated": False, "area": "Kit/Main",
                 "availability": {"iOS": "1.0"}, "compileProbe": PROBE}, **changes)


class UsageCoverage(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.tally = self.root / "usage.json"
        self.put("conformance/probes/" + PROBE + ".swift", "public probe fixture\n")
        self.put("conformance/PASSING.txt", PROBE + "\n")
        self.put(TARGETS, "# Areas\nKit/Main\n")
        self.put("oracle/ORACLE_ENV.json", json.dumps({"runtime": {"version": "26.2"}}))
        self.docs(symbol("Value", "struct"))
        (self.root / "Sources").mkdir()

    def put(self, path, text):
        path = self.root / path
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
        return path

    def docs(self, *entries):
        self.put("api-docs/Kit.json", json.dumps({"module": "Kit", "symbols": entries}))

    def usage(self, types, members=None, second=None):
        apps = [dict(name="First", types=types, members=members or {}, imports={"Kit": 999})]
        if second is not None:
            apps.append(dict(name="Second", types=second, members={}))
        self.put(self.tally, json.dumps(dict(version=1, apps=apps, removed=[])))

    def cli(self, *args, status=0, as_json=True, module="Kit"):
        command = [TOOL, module, self.tally, "--root", self.root, *args]
        if as_json:
            command.append("--json")
        result = run(command)
        self.assertEqual(result.returncode, status, result.stderr)
        if status in (0, 1):
            self.assertEqual(result.stderr, "")
            return json.loads(result.stdout) if as_json else result.stdout
        self.assertEqual(result.stdout, "")
        return result.stderr

    def report_cli(self, status=0):
        result = run([TOOL.with_name("report"), self.tally, "--root", self.root])
        self.assertEqual(result.returncode, status, result.stderr)
        self.assertEqual(result.stdout, "")
        return result.stderr

    def test_first_app_declared_reads_the_built_swift_decls_report(self):
        self.put("Sources/Kit/Value.swift", """public struct Value {
    public func visible() {}
    public func _underscored() {}
    @available(*, unavailable) public func unavailable() {}
    func internalMember() {}
}
""")
        self.put("Sources/Kit/Extension.swift", "extension Value { public var count: Int { 1 } }\n")
        declared = runpy.run_path(str(TOOL.with_name("first-app")))["declared"]
        self.assertEqual(declared(self.root, "Kit"), ({
            name: {False} for name in ("Value", "Value.visible()", "Value._underscored()", "Value.unavailable()", "Value.count")
        }, {}, set(), {}))

    def test_first_app_traps_in_external_extensions_and_unresolved_candidates(self):
        self.docs(symbol("Value", "struct"), symbol("Alternate", "struct"),
                  symbol("Value.run()", "method", compileProbe=None),
                  symbol("Value.ready()", "method", compileProbe=None),
                  symbol("Value.action()", "method", compileProbe=None),
                  symbol("Alternate.action()", "method", compileProbe=None))
        self.put("Sources/Kit/Value.swift", "public struct Value {}\npublic struct Alternate {}\n")
        self.put("Sources/Extensions/Extension.swift", """import Kit
public extension Value {
    func run() { nashiUnimplemented("Value.run()") }
    func action() { nashiUnimplemented("Value.action()") }
}
public extension Kit.Value {
    func ready() {}
}
public extension Alternate {
    func action() {}
}
""")
        self.put("Sources/Unrelated/Value.swift", """public struct Value {
    public func ready() { nashiUnimplemented("Value.ready()") }
}
""")
        self.put("docs/first-app-ownership.json", json.dumps({"version": 2, "groups": [], "aliases": []}))
        self.put("docs/first-app-compile-probes.json", json.dumps({"version": 2, "entries": []}))
        self.put("app/Package.swift", """// swift-tools-version: 6.1
import PackageDescription
let package = Package(name: "Fixture", targets: [.target(name: "Fixture")])
""")
        self.put("app/Sources/Fixture/App.swift", """import Kit
func use(_ value: Value) {
    value.run()
    value.ready()
}
struct Local {
    func action() {}
}
func ambiguous() { unknown.action() }
""")
        result = run([TOOL.with_name("first-app"), "--root", self.root, "--app", self.root / "app"])
        self.assertEqual(result.returncode, 0, result.stderr)
        report = (self.root / "docs/first-app.md").read_text()
        self.assertIn("| .run() | members | 1 | yes | no entry | Value.run() (written receiver root: Value) | Value.run(): yes | app/Sources/Fixture/App.swift (1) |\n", report)
        self.assertIn("| .ready() | members | 1 | yes | no entry | Value.ready() (written receiver root: Value) | Value.ready(): no | app/Sources/Fixture/App.swift (1) |\n", report)
        unresolved, closing = report.split("## Unresolved\n", 1)[1].split("## Symbols with trapping declarations\n", 1)
        self.assertIn("| .action() | members | 1 | unknown | unknown | app declaration also matches; Kit: Alternate.action(), Value.action(); imports: Kit | Kit.Alternate.action(): no; Kit.Value.action(): yes | app/Sources/Fixture/App.swift (1) |\n", unresolved)
        self.assertEqual(closing, "\n| Module | Symbol | Trapping source modules | Reference evidence |\n"
                                  "|---|---|---|---|\n"
                                  "| Kit | Value.action() | Extensions | unresolved candidate |\n"
                                  "| Kit | Value.run() | Extensions | attributed |\n")

    def test_first_app_traps_in_superclasses_and_full_witness_call_names(self):
        self.docs(symbol("Base", "class"), symbol("Middle", "class"),
                  symbol("Child", "class"), symbol("Override", "class"),
                  symbol("Contract", "protocol"),
                  symbol("Child.notification", "property", compileProbe=None),
                  symbol("Override.notification", "property", compileProbe=None),
                  symbol("execute(_:_:)", "function", declaration="func execute(_ value: Int, _ body: () -> Void)"))
        self.put("Sources/Kit/Base.swift", """public class Base {
    public class var notification: Int { nashiUnimplemented("Base.notification") }
}
public class Middle: Base {}
public class Child: Middle, Contract {}
public class Override: Base {
    public override class var notification: Int { 1 }
}
public protocol Contract {}
public extension Contract {
    static var notification: Int { 2 }
}
public func execute(_ value: Int, _ body: () -> Void) { nashiUnimplemented("execute(_:_:)") }
""")
        self.put("docs/first-app-ownership.json", json.dumps({"version": 2, "groups": [], "aliases": []}))
        source = "public probe fixture\n"
        self.put("conformance/goldens/" + PROBE + ".json", json.dumps({
            "schema": 1, "probe": PROBE, "source_sha256": hashlib.sha256(source.encode()).hexdigest(),
            "records": [{"key": "compiles", "kind": "value", "value": True}], "screenshots": []}))
        self.put("docs/first-app-compile-probes.json", json.dumps({"version": 2, "entries": [
            {"probe": PROBE, "reference": "execute(_:)", "symbol": "execute(_:)"}
        ]}))
        self.put("app/Package.swift", """// swift-tools-version: 6.1
import PackageDescription
let package = Package(name: "Fixture", targets: [.target(name: "Fixture")])
""")
        self.put("app/Sources/Fixture/App.swift", """import Kit
let child = Child.notification
let overridden = Override.notification
execute(1) {}
""")
        result = run([TOOL.with_name("first-app"), "--root", self.root, "--app", self.root / "app"])
        self.assertEqual(result.returncode, 0, result.stderr)
        report = (self.root / "docs/first-app.md").read_text()
        self.assertIn("| Child.notification | members | 1 | yes | no entry | Child.notification | Child.notification: yes | app/Sources/Fixture/App.swift (1) |\n", report)
        self.assertIn("| Override.notification | members | 1 | yes | no entry | Override.notification | Override.notification: no | app/Sources/Fixture/App.swift (1) |\n", report)
        self.assertIn(f"| execute(_:) | members | 1 | yes | yes | execute(_:_:) (oracle compiles: {PROBE}) | execute(_:_:): yes | app/Sources/Fixture/App.swift (1) |\n", report)
        self.assertEqual(report.split("## Symbols with trapping declarations\n", 1)[1],
                         "\n| Module | Symbol | Trapping source modules | Reference evidence |\n"
                         "|---|---|---|---|\n"
                         "| Kit | Child.notification | Kit | attributed |\n"
                         "| Kit | execute(_:_:) | Kit | attributed |\n")

    def first_app_reference_columns(self, markdown):
        lines = []
        for line in markdown.splitlines():
            cells = line.split(" | ")
            if len(cells) == 8 and cells[1] in ("types", "members"):
                self.assertTrue(cells[6])
                self.assertTrue(cells[7].endswith(" |"))
                self.assertIn(".swift (", cells[7])
                line = " | ".join(cells[:6]) + " |"
            lines.append(line)
        return "\n".join(lines) + "\n"

    def test_first_app_resolves_extension_properties_and_call_results(self):
        self.docs(symbol("Value", "struct"), symbol("Returned", "struct"),
                  symbol("Mapping", "protocol"), symbol("Returned:Mapping", "conformance"),
                  symbol("Value.environment", "property"), symbol("Value.userInfo", "property"),
                  symbol("Value.items", "property", declaration="var items: [Returned] { get }"),
                  symbol("Returned.detail", "property"),
                  symbol("Value.make()", "method", declaration="func make() -> Returned"),
                  symbol("Mapping.map(_:)", "method"),
                  symbol("Returned.choice", "property"),
                  symbol("Value.convert(using:)", "method", declaration="func convert(using value: Returned) -> Int"),
                  symbol("ExternalError.description", "property"),
                  symbol("Value.load(_:)", "method", declaration="func load(_ value: Int)"),
                  symbol("Value.load(_:)", "method", declaration="func load(_ value: Float80)",
                         availability={"iOS": None, "macOS": "10.0"}, compileProbe=None),
                  symbol("Value.save(_:)", "method", declaration="func save(_ value: Int)"),
                  symbol("Value.save(_:)", "method", declaration="func save(_ value: Float80)",
                         availability={"iOS": None}, compileProbe=None),
                  symbol("Value.macOnly(_:)", "method", declaration="func macOnly(_ value: Int)",
                         availability={"iOS": None, "macOS": "10.0"}, compileProbe=None))
        self.put("docs/first-app-ownership.json", json.dumps({"version": 2, "groups": [], "aliases": []}))
        context_probe = "Kit/FirstAppInventory/compile_ownership_member_contextual"
        context_source = "// Fixture: Value accepts Returned.otherChoice in contextual(_:)\n"
        self.put("conformance/probes/" + context_probe + ".swift", context_source)
        self.put("conformance/goldens/" + context_probe + ".json", json.dumps({
            "schema": 1, "probe": context_probe, "source_sha256": hashlib.sha256(context_source.encode()).hexdigest(),
            "records": [{"key": "compiles", "kind": "value", "value": True}], "screenshots": []}))
        self.put("docs/first-app-compile-probes.json", json.dumps({"version": 2, "entries": [
            {"probe": context_probe, "reference": "^contextual(_:)..otherChoice", "symbol": "Returned.otherChoice"}]}))
        self.put("app/Package.swift", """// swift-tools-version: 6.1
import PackageDescription
let package = Package(name: "Fixture", targets: [.target(name: "Fixture")])
""")
        self.put("app/Sources/Fixture/App.swift", """import Kit
struct Local {
    var environment: Int
    var choice: Int
    var otherChoice: Int
    var description: Int
    func map(_ transform: () -> Int) {}
}
extension Value {
    func localResult() -> Returned { fatalError() }
    func use() {
        _ = environment["key"]
        _ = userInfo
        _ = unknownProperty
        _ = items.first?.detail
        _ = make().map { $0 }
        _ = localResult().map { $0 }
        _ = self.convert(using: .choice)
        _ = self.contextual(.otherChoice)
        self.load(1)
        self.save(1)
        self.macOnly(1)
    }
    func shadow(environment: Int) { _ = environment }
    func shadowLocal() { let userInfo = 1; _ = userInfo; let unknownProperty = 2; _ = unknownProperty }
    var ownProperty: Int { get { 0 } set { _ = newValue } }
    func ownRead() { _ = ownProperty }
    func handle() { do { try work() } catch { _ = error } }
}
func show(error: ExternalError) { _ = error.description }
""")
        (self.root / "packages").mkdir()
        result = run([TOOL.with_name("first-app"), "--root", self.root,
                      "--app", self.root / "app", "--packages", self.root / "packages"])
        self.assertEqual(result.returncode, 0, result.stderr)
        report = self.first_app_reference_columns((self.root / "docs/first-app.md").read_text())
        # Only an overload that the documentation gives to other platforms and not to iOS is left out.
        self.assertIn("| .load(_:) | members | 1 | yes | yes | Value.load(_:) (written receiver root: Value) |\n", report)
        self.assertIn("| .save(_:) | members | 1 | some | some | Value.save(_:)", report)
        self.assertIn("| .macOnly(_:) | members | 1 | no | no entry | Value.macOnly(_:)", report)
        self.assertIn("| .environment | members | 1 | yes | yes | Value.environment (written receiver root: Value) |\n", report)
        self.assertIn("| .userInfo | members | 1 | yes | yes | Value.userInfo (written receiver root: Value) |\n", report)
        self.assertIn("| .detail | members | 1 | yes | yes | Returned.detail (documented receiver result: Value.items.first) |\n", report)
        unresolved = report.split("## Unresolved\n", 1)[1]
        self.assertIn("| .unknownProperty | members | 1 | unknown | unknown | receiver or prefix: Kit; written receiver root: Value; imports: Kit |\n", unresolved)
        self.assertNotIn("| .ownProperty |", report)
        self.assertNotIn("| .newValue |", report)
        self.assertNotIn("| .error |", report)
        self.assertIn("| .map() | members | 1 | yes | yes | Mapping.map(_:) (documented receiver result: Value.make()) |\n", report)
        self.assertIn("| .map() | members | 1 | yes | yes | Mapping.map(_:) (resolved app property chain: Value.localResult()) |\n", report)
        self.assertIn("| .description | members | 1 | yes | yes | ExternalError.description (written receiver root: ExternalError) |\n", report)
        self.assertIn("| .choice | members | 1 | yes | yes | Returned.choice (documented argument type: Returned) |\n", report)
        self.assertIn(f"| .otherChoice | members | 1 | no | no | Returned.otherChoice (oracle argument type: Returned) (oracle compiles: {context_probe}) (receiver candidate) |\n", report)

    def test_first_app_resolves_aliases_and_collection_elements(self):
        self.docs(symbol("Value", "struct"), symbol("Value.init(_:)", "init"),
                  symbol("Value.value", "property"), symbol("Mapping", "protocol"),
                  symbol("Value:Mapping", "conformance"), symbol("Mapping.map(_:)", "method"),
                  symbol("Item", "struct"), symbol("Item.name", "property"),
                  symbol("Item.value", "property"), symbol("Item.url", "property"),
                  symbol("Components", "struct"),
                  symbol("Components.items", "property", declaration="var items: [Item]? { get }"))
        self.put("docs/first-app-ownership.json", json.dumps({"version": 2, "groups": [], "aliases": []}))
        self.put("docs/first-app-compile-probes.json", json.dumps({"version": 2, "entries": []}))
        self.put("app/Package.swift", """// swift-tools-version: 6.1
import PackageDescription
let package = Package(name: "Fixture", targets: [.target(name: "Fixture")])
""")
        self.put("app/Sources/Fixture/App.swift", """import Kit
typealias LocalStore<T> = Value<T>
extension LocalStore {
    func ownMember() {}
    func use() {
        _ = value
        _ = self.value
        _ = map({ $0 })
        self.ownMember()
    }
}
struct Holder {
    let store: LocalStore<Int>
    init(store: LocalStore<Int> = .init(1)) { self.store = store }
    func read() { _ = self.store.value }
}
let explicit = LocalStore<Int>(2)
func read(items: Set<Item>, components: Components) {
    _ = items.first?.url
    guard let query = components.items else { return }
    if let item = query.first(where: { $0.name == "key" }) { _ = item.value }
}
""")
        (self.root / "packages").mkdir()
        result = run([TOOL.with_name("first-app"), "--root", self.root,
                      "--app", self.root / "app", "--packages", self.root / "packages"])
        self.assertEqual(result.returncode, 0, result.stderr)
        report = self.first_app_reference_columns((self.root / "docs/first-app.md").read_text())
        section = report.split("## Kit\n", 1)[1].split("## Unresolved\n", 1)[0]
        self.assertIn("| Value.init(_:) | members | 1 | yes | yes | Value.init(_:) |\n", section)
        self.assertIn("| .init(_:) | members | 1 | yes | yes | Value.init(_:) (written receiver root: Value) |\n", section)
        values = [line.split(" | ") for line in section.splitlines()
                  if "Value.value (written receiver root: Value)" in line]
        self.assertEqual(sum(int(row[2]) for row in values), 3)
        self.assertTrue(all(row[3:5] == ["yes", "yes"] for row in values))
        self.assertIn("| .map(_:) | members | 1 | yes | yes | Mapping.map(_:) (documented receiver result: Value) |\n", section)
        self.assertIn("| .url | members | 1 | yes | yes | Item.url (documented receiver result: Set&lt;Item&gt;.first) |\n", section)
        self.assertIn("| .name | members | 1 | yes | yes | Item.name (documented receiver result: Components.items.first) |\n", section)
        self.assertIn("| .value | members | 1 | yes | yes | Item.value (documented receiver result: Components.items.first(where:)) |\n", section)
        self.assertNotIn("ownMember()", section)

    def test_first_app_nested_constructor_factory_and_closure_context(self):
        self.docs(symbol("Value", "struct"), symbol("Value.Nested", "struct"),
                  symbol("Value.Nested.init(_:)", "init"),
                  symbol("Value.factory()", "method", declaration="static func factory() -> Value"),
                  symbol("Value.delay(_:)", "method"),
                  symbol("Value.init(style:)", "init", declaration="init(style: Style)"),
                  symbol("Style", "enum"), symbol("Style.medium", "property"),
                  symbol("Container", "struct"), symbol("Metric", "struct"),
                  symbol("Metric.width", "property"), symbol("Proxy", "struct"),
                  symbol("Window", "struct"), symbol("Window.frame", "property"),
                  symbol("Level", "struct"), symbol("Level.rawValue", "property"),
                  symbol("OtherLevel.newRaw", "property"))
        self.put("docs/first-app-ownership.json", json.dumps({"version": 2, "groups": [], "aliases": []}))
        probe = "Kit/FirstAppInventory/compile_ownership_contexts"
        source = "// Fixture typed closure and getter result witnesses\n"
        self.put("conformance/probes/" + probe + ".swift", source)
        self.put("conformance/goldens/" + probe + ".json", json.dumps({
            "schema": 1, "probe": probe, "source_sha256": hashlib.sha256(source.encode()).hexdigest(),
            "records": [{"key": "compiles", "kind": "value", "value": True}], "screenshots": []}))
        self.put("docs/first-app-compile-probes.json", json.dumps({"version": 2, "entries": [
            {"probe": probe, "reference": "Container.init(content:).<closure0:0>", "symbol": "Proxy", "resultType": "Proxy",
             "related": [
                 {"reference": "Proxy.size", "symbol": "Proxy.size", "resultType": "Metric"},
                 {"reference": "Value.windows", "symbol": "Value.windows", "resultType": "Array<Window>"},
                 {"reference": "Window.level", "symbol": "Window.level", "resultType": "Level"},
                 {"reference": "Level.newRaw", "symbol": "Level.newRaw"}]}]}))
        self.put("app/Package.swift", """// swift-tools-version: 6.1
import PackageDescription
let package = Package(name: "Fixture", targets: [.target(name: "Fixture")])
""")
        self.put("app/Sources/Fixture/App.swift", """import Kit
extension Value {
    static var nested: Value.Nested = Nested(1)
}
let delayed = Value.factory().delay(1)
let styled = Value(style: .medium)
let container = Container(content: { proxy in proxy.size.width })
func draw(value: Value) {
    value.windows.sorted(by: { $0.level.rawValue < $1.level.rawValue }).forEach { window in
        _ = window.frame
        _ = window.level.newRaw
    }
}
""")
        (self.root / "packages").mkdir()
        result = run([TOOL.with_name("first-app"), "--root", self.root,
                      "--app", self.root / "app", "--packages", self.root / "packages"])
        self.assertEqual(result.returncode, 0, result.stderr)
        report = self.first_app_reference_columns((self.root / "docs/first-app.md").read_text())
        self.assertIn("| Value.Nested.init(_:) | members | 1 | yes | yes | Value.Nested.init(_:) |\n", report)
        self.assertIn("| .delay(_:) | members | 1 | yes | yes | Value.delay(_:) (documented receiver result: Value.factory()) |\n", report)
        self.assertIn("| .medium | members | 1 | yes | yes | Style.medium (documented argument type: Style) |\n", report)
        self.assertIn(f"| .size | members | 1 | no | no | Proxy.size (oracle receiver result: Container.init(content:).&lt;closure0:0&gt;) (oracle compiles: {probe}) (receiver candidate) |\n", report)
        self.assertIn("| .width | members | 1 | yes | yes | Metric.width (oracle receiver result: Container.init(content:).&lt;closure0:0&gt;.size) |\n", report)
        self.assertIn("| .rawValue | members | 2 | yes | yes | Level.rawValue (oracle receiver result: Value.windows.&lt;element&gt;.level) |\n", report)
        self.assertIn("| .frame | members | 1 | yes | yes | Window.frame (oracle receiver result: Value.windows.sorted(by:).&lt;element&gt;) |\n", report)
        self.assertIn(f"| .newRaw | members | 1 | no | no | Level.newRaw (oracle receiver result: Value.windows.sorted(by:).&lt;element&gt;.level) (oracle compiles: {probe}) (receiver candidate) |\n", report)
        self.assertNotIn("OtherLevel.newRaw", report)

    def test_first_app_report_reads_production_and_dependency_sources(self):
        self.docs(symbol("Value", "struct"), symbol("Value.init()", "init"),
                  symbol("Value.missing", "property", compileProbe=None),
                  symbol("Value.shared", "property", declaration="class var shared: Value { get }", compileProbe=None),
                  symbol("Value.other", "property", declaration="var other: Reexported { get }", compileProbe=None),
                  symbol("Value.target", "property", declaration="var target: OtherValue? { get set }", compileProbe=None),
                  symbol("OtherValue.choice", "property", declaration="static var choice: OtherValue { get }", compileProbe=None),
                  symbol("Value.convert(using:)", "method", declaration="static func convert(using value: OtherValue) -> Int", compileProbe=None),
                  symbol("OtherValue", "struct", compileProbe=None),
                  symbol("SharedName", "struct", compileProbe=None),
                  symbol("Value.action()", "method", compileProbe=None),
                  symbol("Value.uniqueMethod()", "method", compileProbe=None),
                  symbol("callback()", "function", compileProbe=None),
                  symbol("localCallback()", "function", compileProbe=None),
                  symbol("AliasValue", "typealias", declaration="typealias AliasValue = Other.AliasValue", compileProbe=None))
        self.put("Sources/Kit/Value.swift", "public struct OtherValue {}\npublic extension Value { init() { nashiUnimplemented(\"Value.init()\") } }\n")
        self.put("app/Package.swift", """// swift-tools-version: 6.1
import PackageDescription
let package = Package(name: "Fixture", dependencies: [
    .package(url: "https://example.com/Dependency", from: "1.0.0")
], targets: [
    .target(name: "Fixture", dependencies: [.product(name: "Dependency", package: "Dependency")], exclude: ["Excluded.swift"]),
    .testTarget(name: "FixtureTests", dependencies: ["Fixture"])
])
""")
        self.put("api-docs/Other.json", json.dumps(dict(module="Other", symbols=[
            symbol("Reexported", "struct", area="Other/Main", compileProbe=None),
            symbol("SharedName", "struct", area="Other/Main", compileProbe=None),
            symbol("AliasValue", "struct", area="Other/Main", compileProbe=None)])))
        self.put("app/Sources/Fixture/App.swift", """import Kit
let v = Value()
let x = Value.missing
let absent = Value.notInventoried
let sameType = Value.shared.notInventoried
let optionalResult = Value().unlisted()
Value.shared.target = .choice
Value.shared.unknown = .choice
let converted = Value.convert(using: .choice)
struct Slot {
    var selected: OtherValue?
    func set() { self.selected = .choice }
}
let inferredReceiver = unknownReceiver.uniqueMethod()
let documentedReexport = unknownReceiver.reexportedCall()
let unrelated: Uncatalogued
let contradictory = unrelated.uniqueMethod()
let collection: [Value] = []
let contradictoryCollection = collection.uniqueMethod()
let implicitFactory = .uniqueMethod()
let local: Value.LocalNested
let reexported: Reexported
let unknown: Uncatalogued
let never: Never
let shared: SharedName
let alias: AliasValue
let explicitAlias: Kit.AliasValue
struct Own {
    func ownMethod() { appFunction(label: 1) }
    func action() {}
    func run(callback: () -> Void) {
        self.action()
        callback()
        ownMethod()
        let localCallback = {}
        localCallback()
        let closure = { (typedCallback: () -> Void) in typedCallback() }
        closure({})
        let simpleClosure = { simpleCallback in simpleCallback() }
        simpleClosure({})
        Value.appExtension()
        _ = Value.appProperty
    }
}
extension Value {
    static func appExtension() {}
    static var appProperty: Int { 0 }
}
""")
        self.put("app/Sources/Fixture/Functions.swift", "func appFunction(label: Int) {}\n")
        self.put("app/Sources/Fixture/NewKit.swift", """import NewKit
let explicit: NewKit.Missing
let planned: PlannedType
let plannedOnly: PlannedOnly
let member = PlannedType.missingMember
let transformed = planned.newModifier()
let explicitMember = planned.action()
let wrapped: PlannedType<Own>
let wrappedMember = wrapped.action()
let localMember = planned.localMember()
extension NewKit.PlannedType {
    func localMember() {}
    func make() -> Self { return .init(get: {}, set: {}) }
}
let chain = planned.child.unlisted()
let longChain = planned.one.two.newModifier()
let multiple = PlannedType.multiple()
@PlannedType(.unique) actor Repo {}
extension Repo {
    func use() { generated.newModifier() }
}
struct AppView: PlannedType {
    @PlannedType var wrappedValue: Int
    init() { self._wrappedValue = .init(initialValue: 1) }
    let worker: Own
    func exercise() { self.worker.action(); self.worker.ownMethod() }
}
""")
        self.put("app/Sources/Fixture/Chain.swift", """import Kit
import NewKit
extension Value { var next: PlannedType { fatalError() } }
let knownChain = Value.shared.next.newModifier()
let unknownChain = Value.shared.unresolved.notInventoried
let documentedChain = Value.shared.other.receiverMember()
""")
        ownership = {"version": 2, "groups": [{
            "module": "NewKit", "basis": "planned", "source": "fixture planning list",
            "roots": ["PlannedType", "PlannedOnly"], "members": ["newModifier"]}, {
            "module": "Other", "basis": "documented", "source": "fixture documented member",
            "roots": [], "members": ["reexportedCall"]}],
            "aliases": [{"module": "Kit", "name": "AliasValue", "targetModule": "Other", "target": "AliasValue",
                         "source": "fixture alias memo"}]}
        ownership_path = self.put("docs/first-app-ownership.json", json.dumps(ownership))
        type_probe = "NewKit/FirstAppInventory/compile_ownership_type_PlannedType"
        member_probe = "NewKit/FirstAppInventory/compile_ownership_member_newModifier"
        generated_probe = "NewKit/FirstAppInventory/compile_ownership_member_generated"
        multiple_one = "NewKit/FirstAppInventory/compile_ownership_member_multiple_one"
        multiple_two = "NewKit/FirstAppInventory/compile_ownership_member_multiple_two"
        host_probe = "HostKit/FirstAppInventory/compile_ownership_type_HostType"
        targeted_host_probe = "HostKit/FirstAppInventory/compile_ownership_type_TargetedType"
        targeted_target_probe = "Kit/Main/compile_HostKit_TargetedType"
        mixed_host_probe = "HostKit/FirstAppInventory/compile_ownership_type_MixedType"
        mixed_target_probe = "HostKit/Target/compile_ownership_type_MixedType"
        self.put("app/Sources/Fixture/Host.swift", "import HostKit\nlet host: HostKit.HostType\nlet targeted: HostKit.TargetedType\nlet mixed: HostKit.MixedType\n")
        self.put(TARGETS, "Kit/Main\nNewKit/FirstAppInventory\nHostKit/Target\n")
        golden_paths = {}
        golden_documents = {}
        for probe in (type_probe, member_probe, generated_probe, multiple_one, multiple_two, host_probe, targeted_host_probe, targeted_target_probe,
                      mixed_host_probe, mixed_target_probe):
            source = "// Fixture compile witness " + probe + "\n"
            if probe == targeted_target_probe:
                source += "import HostKit\nlet _: HostKit.TargetedType.Type = HostKit.TargetedType.self\n"
            self.put("conformance/probes/" + probe + ".swift", source)
            golden = {"schema": 1, "probe": probe, "source_sha256": hashlib.sha256(source.encode()).hexdigest(),
                      "records": [{"key": "compiles", "kind": "value", "value": True}], "screenshots": []}
            golden_documents[probe] = golden
            golden_paths[probe] = self.put("conformance/goldens/" + probe + ".json", json.dumps(golden))
        self.put("conformance/PASSING.txt", "\n".join(sorted((PROBE, type_probe, multiple_one, targeted_target_probe))) + "\n")
        compile_map = {"version": 2, "entries": [
            {"probe": type_probe, "reference": "PlannedType", "symbol": "PlannedType",
             "related": [{"reference": "PlannedType.unique", "symbol": "PlannedType(.unique)"}]},
            {"probe": member_probe, "reference": ".newModifier()", "symbol": "PlannedType.newModifier()"},
            {"probe": generated_probe, "reference": "PlannedType.generated", "symbol": "PlannedType.generated"},
            {"probe": multiple_one, "reference": "PlannedType.multiple()", "symbol": "PlannedType.multiple()"},
            {"probe": host_probe, "reference": "HostType", "symbol": "HostType"},
            {"probe": targeted_host_probe, "reference": "TargetedType", "symbol": "TargetedType", "targetProbe": targeted_target_probe},
            {"probe": mixed_host_probe, "reference": "MixedType", "symbol": "MixedType"},
            {"probe": mixed_target_probe, "reference": "MixedType", "symbol": "MixedType"},
            {"probe": multiple_two, "reference": "PlannedType.multiple()", "symbol": "PlannedType.multiple()"}]}
        map_path = self.put("docs/first-app-compile-probes.json", json.dumps(compile_map))
        self.put("app/Sources/Fixture/Excluded.swift", "import Kit\nlet x = Excluded()\n")
        self.put("app/Tests/FixtureTests/Tests.swift", "import Kit\nlet x = Excluded()\n")
        self.put("packages/dependency/Package.swift", """// swift-tools-version: 6.1
import PackageDescription
let package = Package(name: "Dependency", products: [.library(name: "Dependency", targets: ["Dependency"])],
    targets: [.target(name: "Dependency")])
""")
        self.put("packages/dependency/Sources/Dependency/Dependency.swift", "import Kit\nlet v: OtherValue\nextension Value { struct LocalNested {} }\n")
        output = self.put("docs/first-app.md", "old report\n")
        command = [TOOL.with_name("first-app"), "--root", self.root,
                   "--app", self.root / "app", "--packages", self.root / "packages"]
        result = run(command)
        self.assertEqual(result.returncode, 0, result.stderr)
        full_report = output.read_text()
        report = self.first_app_reference_columns(full_report)
        self.assertIn("| Kit | 17 | 41 | 3 | 2 | 0 |\n", report)
        self.assertIn("| NewKit | 17 | 24 | 3 | 3 | 1 |\n", report)
        self.assertIn("| NewKit.Missing | types | 1 | no | no entry | Missing (explicit module qualifier) |\n", report)
        self.assertIn("| Value.notInventoried | members | 1 | no | no entry | Value.notInventoried (receiver type inventory or declaration) |\n", report)
        self.assertIn("| .notInventoried | members | 1 | no | no entry | .notInventoried (documented receiver result: Value.shared) |\n", report)
        self.assertIn("| .choice | members | 1 | no | no entry | OtherValue.choice (documented receiver result: Value.shared.target) |\n", report)
        self.assertIn("| .choice | members | 1 | no | no entry | OtherValue.choice (written receiver root: OtherValue) |\n", report)
        self.assertIn("| .choice | members | 1 | no | no entry | OtherValue.choice (documented argument type: OtherValue) |\n", report)
        self.assertIn(f"| PlannedType | types | 8 | yes | yes | PlannedType (oracle compiles: {type_probe}) |\n", report)
        self.assertIn(f"| PlannedType.missingMember | members | 1 | no | no entry | PlannedType.missingMember (root oracle compile: {type_probe}) |\n", report)
        self.assertIn(f"| .newModifier() | members | 1 | no | no | PlannedType.newModifier() (written receiver root: PlannedType) (oracle compiles: {member_probe}) (receiver candidate) |\n", report)
        self.assertIn(f"| .newModifier() | members | 1 | no | no | PlannedType.newModifier() (long receiver chain root: PlannedType.one.two) (oracle compiles: {member_probe}) (receiver candidate) |\n", report)
        self.assertIn(f"| .newModifier() | members | 1 | no | no | PlannedType.newModifier() (written receiver root: PlannedType.generated) (oracle compiles: {member_probe}) (receiver candidate) |\n", report)
        self.assertIn(f"| .newModifier() | members | 1 | no | no | PlannedType.newModifier() (resolved app property chain: Value.shared.next) (oracle compiles: {member_probe}) (receiver candidate) |\n", report)
        self.assertIn("| .action() | members | 1 | no | no entry | .action() (written receiver root: PlannedType) |\n", report)
        self.assertIn("| .uniqueMethod() | members | 1 | no | no entry | Value.uniqueMethod() (inventory receiver candidate) |\n", report)
        self.assertIn(f"| .unique | members | 1 | yes | yes | PlannedType(.unique) (attribute argument origin: PlannedType) (oracle compiles: {type_probe}) (receiver candidate) |\n", report)
        self.assertIn("| .init(initialValue:) | members | 1 | no | no entry | PlannedType.init(initialValue:) (written receiver root: PlannedType) |\n", report)
        self.assertNotIn("| ._wrappedValue |", report)
        self.assertIn("| .init(get:set:) | members | 1 | no | no entry | .init(get:set:) (written receiver root: PlannedType) |\n", report)
        self.assertIn(f"| PlannedType.generated | members | 1 | no | no | PlannedType.generated (oracle compiles: {generated_probe}) |\n", report)
        self.assertNotIn("| .unlisted() | members | 1 | no |", report)
        self.assertIn("| .child | members | 1 | no | no entry | .child (written receiver root: PlannedType) |\n", report)
        self.assertIn("| PlannedOnly | types | 1 | no | no entry | PlannedOnly (planned ownership: fixture planning list) |\n", report)
        self.assertIn(f"| PlannedType.multiple() | members | 1 | some | some | PlannedType.multiple() (oracle compiles: {multiple_one}, {multiple_two}) (Linux: {multiple_one} PASS, {multiple_two} is not listed in conformance/PASSING.txt) |\n", report)
        self.assertIn("| Other | 4 | 4 | 0 | 0 | 0 |\n", report)
        self.assertIn("| Reexported | types | 1 | no | no entry | Reexported |\n", report)
        self.assertIn("| .reexportedCall() | members | 1 | no | no entry | .reexportedCall() (documented ownership: fixture documented member) |\n", report)
        self.assertIn("| .receiverMember() | members | 1 | no | no entry | .receiverMember() (documented receiver result: Value.shared.other) |\n", report)
        self.assertIn("| AliasValue | types | 1 | no | no entry | AliasValue; Kit.AliasValue aliases Other.AliasValue (fixture alias memo) |\n", report)
        self.assertIn("| Kit.AliasValue | types | 1 | no | no entry | AliasValue |\n", report)
        self.assertIn(f"| HostKit.HostType | types | 1 | no | no | HostType (oracle compiles: {host_probe}) |\n", report)
        self.assertIn(f"| HostKit.TargetedType | types | 1 | yes | no | TargetedType (oracle compiles: {targeted_host_probe}) (target evidence: {targeted_target_probe}) |\n", report)
        unresolved = report.split("## Unresolved\n", 1)[1]
        self.assertIn("| Uncatalogued | types | 2 | unknown | unknown | imports: Kit |\n", unresolved)
        self.assertIn("| Never | types | 1 | unknown | unknown | imports: Kit |\n", unresolved)
        self.assertIn("| SharedName | types | 1 | unknown | unknown | Kit: SharedName; Other: SharedName; imports: Kit |\n", unresolved)
        self.assertIn("| .action() | members | 2 | unknown | unknown | app declaration also matches; Kit: Value.action(); imports: Kit, NewKit |\n", unresolved)
        self.assertIn("| .action() | members | 1 | unknown | unknown | app declaration also matches; NewKit: .action(); written generic receiver root: PlannedType; imports: NewKit |\n", unresolved)
        self.assertIn("| .uniqueMethod() | members | 1 | unknown | unknown | Kit: Value.uniqueMethod(); written receiver root: Uncatalogued; imports: Kit |\n", unresolved)
        self.assertIn("| .uniqueMethod() | members | 1 | unknown | unknown | Kit: Value.uniqueMethod(); written generic receiver root: Array; imports: Kit |\n", unresolved)
        self.assertIn("| .uniqueMethod() | members | 1 | unknown | unknown | Kit: Value.uniqueMethod(); imports: Kit |\n", unresolved)
        self.assertIn("| .ownMethod() | members | 1 | unknown | unknown | app declaration also matches; imports: NewKit |\n", unresolved)
        self.assertIn("| .unlisted() | members | 1 | unknown | unknown | imports: NewKit |\n", unresolved)
        self.assertIn("| .unlisted() | members | 1 | unknown | unknown | imports: Kit |\n", unresolved)
        self.assertIn("| .choice | members | 1 | unknown | unknown | Kit: OtherValue.choice; long receiver chain root: Value.shared.unknown; imports: Kit |\n", unresolved)
        self.assertIn("| .notInventoried | members | 1 | unknown | unknown | imports: Kit, NewKit |\n", unresolved)
        self.assertIn("| .localMember() | members | 1 | unknown | unknown | app declaration also matches; NewKit: .localMember(); written receiver root: PlannedType; imports: NewKit |\n", unresolved)
        for app_name in ("appFunction(label:)", "ownMethod()", "callback()", "localCallback()",
                         "typedCallback()", "simpleCallback()", "closure(_:)", "simpleClosure(_:)",
                         "Value.appExtension()", "Value.appProperty", "Value.LocalNested"):
            self.assertNotIn("| " + app_name + " |", report)
        self.assertIn("| OtherValue | types | 2 | yes | no entry | OtherValue |\n", report)
        self.assertIn("| Value.init() | members | 2 | yes | yes | Value.init() | Value.init(): yes | app/Sources/Fixture/App.swift (2) |\n", full_report)
        self.assertIn("| OtherValue | types | 2 | yes | no entry | OtherValue | OtherValue: no | app/Sources/Fixture/App.swift (1), packages/dependency/Sources/Dependency/Dependency.swift (1) |\n", full_report)
        self.assertTrue(full_report.endswith("| Kit | Value.init() | Kit | attributed |\n"))
        manifest = self.root / "app/Package.swift"
        production_manifest = manifest.read_text()
        manifest.write_text(production_manifest.replace(
            'dependencies: [.product(name: "Dependency", package: "Dependency")], exclude:',
            'dependencies: [], exclude:').replace(
            'dependencies: ["Fixture"])',
            'dependencies: ["Fixture", .product(name: "Dependency", package: "Dependency")])'))
        result = run(command)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(output.read_text(), full_report)
        manifest.write_text(production_manifest)
        self.assertIn("| Value.init() | members | 2 | yes | yes | Value.init() |\n", report)
        self.assertIn("| Value.missing | members | 1 | no | no entry | Value.missing |\n", report)
        self.assertNotIn("Excluded", report)
        self.assertNotIn("old report", report)
        verdict_path = self.put("current.json", json.dumps({"probes": [
            {"id": host_probe, "result": "PASS"}, {"id": targeted_host_probe, "result": "PASS"},
            {"id": type_probe, "result": "PASS"}, {"id": multiple_one, "result": "FAIL"},
            {"id": mixed_host_probe, "result": "PASS"}, {"id": mixed_target_probe, "result": "FAIL"}],
            "target_areas": ["HostKit/Target"]}))
        result = run(command + ["--verdicts", verdict_path])
        self.assertEqual(result.returncode, 0, result.stderr)
        full_report = output.read_text()
        report = self.first_app_reference_columns(full_report)
        self.assertIn(f"| HostKit.HostType | types | 1 | unknown | yes | HostType (oracle compiles: {host_probe}) |\n", report)
        self.assertIn(f"| HostKit.TargetedType | types | 1 | yes | yes | TargetedType (oracle compiles: {targeted_host_probe}) (target evidence: {targeted_target_probe}) |\n", report)
        self.assertIn(f"| PlannedType.multiple() | members | 1 | no | no | PlannedType.multiple() (oracle compiles: {multiple_one}, {multiple_two}) |\n", report)
        self.assertIn(f"| PlannedType | types | 8 | unknown | yes | PlannedType (oracle compiles: {type_probe}) |\n", report)
        self.assertIn(f"| HostKit.MixedType | types | 1 | no | some | MixedType (oracle compiles: {mixed_host_probe}, {mixed_target_probe}) (Linux: {mixed_host_probe} PASS, {mixed_target_probe} is FAIL) |\n", report)
        result = run(command + ["--verdicts", verdict_path, "--verdicts", verdict_path])
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn("duplicate current verdicts", result.stderr)
        self.assertEqual(output.read_text(), full_report)
        golden_paths[member_probe].unlink()
        result = run(command)
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn(f"{member_probe}: missing or unusable oracle golden", result.stderr)
        self.assertEqual(output.read_text(), full_report)
        golden_paths[member_probe].write_text(json.dumps(golden_documents[member_probe]))
        related = compile_map["entries"][0]["related"]
        related.append(related[0])
        map_path.write_text(json.dumps(compile_map))
        result = run(command)
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn(f"{type_probe}: invalid or duplicate related compile reference", result.stderr)
        self.assertEqual(output.read_text(), full_report)
        related.pop()
        compile_map["entries"].append(compile_map["entries"][0])
        map_path.write_text(json.dumps(compile_map))
        result = run(command)
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn(f"duplicate first-app compile probe {type_probe}", result.stderr)
        self.assertEqual(output.read_text(), full_report)
        compile_map["entries"].pop()
        saved_entry = compile_map["entries"].pop()
        map_path.write_text(json.dumps(compile_map))
        result = run(command)
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn(f"unmapped first-app ownership probes: {multiple_two}", result.stderr)
        self.assertEqual(output.read_text(), full_report)
        compile_map["entries"].append(saved_entry)
        map_path.write_text(json.dumps(compile_map))
        ownership_path.unlink()
        result = run(command)
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn("docs/first-app-ownership.json is missing", result.stderr)
        self.assertEqual(output.read_text(), full_report)
        ownership["groups"][0]["roots"].append("PlannedType")
        self.put("docs/first-app-ownership.json", json.dumps(ownership))
        result = run(command)
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn("duplicate ownership name NewKit.PlannedType", result.stderr)
        self.assertEqual(output.read_text(), full_report)
        ownership["groups"][0]["roots"].pop()
        self.put("docs/first-app-ownership.json", json.dumps(ownership))
        self.put("packages/dependency/Sources/Dependency/Dependency.swift", "let = {\n")
        result = run(command)
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn("untallied sources", result.stderr)
        self.assertEqual(output.read_text(), full_report)

    def test_markdown_report_all_modules_prefix_shares_and_causes(self):
        self.docs(symbol("Value", "struct"), symbol("Value.stub", "property", compileProbe=None),
                  symbol("Value.tail", "property", compileProbe=None))
        self.put(TARGETS, "Kit/Main\nOther/Main\n")
        self.put("api-docs/Other.json", json.dumps(dict(module="Other", symbols=[
            symbol("Second", "struct", area="Other/Main", compileProbe=None)])))
        self.put("Sources/Kit/stub.swift", 'nashiUnimplemented("Value.stub")\n')
        self.usage({"Value": 90, "Second": 7}, {"Value.stub": 5, "Value.tail": 5, ".unknown": 1000})
        output = self.put("docs/api-coverage.md", "old report\n")
        self.assertEqual(self.report_cli(), "")
        report = output.read_text()
        self.assertIn("| Kit | 100 | 95 | 90 | 94.7% | 1/2 | 50.0% |\n", report)
        self.assertIn("| Other | 7 | 7 | 0 | 0.0% | 0/1 | 0.0% |\n", report)
        self.assertIn("| Value.stub | members | 5 | Kit/Main: an unimplemented trap names Value.stub<br>Kit/Main: api-docs names no compile probe |\n", report)
        self.assertIn("| Second | types | 7 | Other/Main: api-docs names no compile probe |\n", report)
        self.assertIn("Unattributed member references excluded: 1000.", report)
        self.assertNotIn("Value.tail", report)
        self.assertNotIn("old report", report)
        self.assertEqual(self.report_cli(), "")
        self.assertEqual(output.read_text(), report)
        self.tally.write_text("{}")
        self.assertIn("version 1", self.report_cli(status=3))
        self.assertEqual(output.read_text(), report)

    def test_markdown_report_includes_coregraphics_from_foundation_target_area(self):
        probe = "Foundation/CGFloat/compile_type_CGFloat"
        self.put("conformance/probes/" + probe + ".swift", "public probe fixture\n")
        self.put("conformance/PASSING.txt", probe + "\n")
        self.put(TARGETS, "Foundation/CGFloat\n")
        self.put("api-docs/Foundation.json", json.dumps(dict(module="Foundation", symbols=[])))
        self.put("api-docs/CoreGraphics.json", json.dumps(dict(module="CoreGraphics", symbols=[
            symbol("CGFloat", "struct", area="CoreGraphics/CGFloat", compileProbe=probe),
            symbol("CGFloat.native", "property", area="CoreGraphics/CGFloat", compileProbe=probe)])))
        self.usage({"CGFloat": 90}, {"CGFloat.native": 10})
        output = self.put("docs/api-coverage.md", "old report\n")
        self.assertEqual(self.report_cli(), "")
        report = output.read_text()
        self.assertIn("| CoreGraphics | 100 | 100 | 100 | 100.0% | 2/2 | 100.0% |\n", report)
        self.assertIn("| Foundation | 0 | 0 | 0 | N/A | 0/0 | N/A |\n", report)
        self.assertIn("## CoreGraphics\n", report)

    def test_markdown_report_empty_population_and_missing_module(self):
        self.usage({"Foreign": 1})
        output = self.put("docs/api-coverage.md", "old report\n")
        self.assertEqual(self.report_cli(), "")
        report = output.read_text()
        self.assertIn("| Kit | 0 | 0 | 0 | N/A | 0/0 | N/A |\n", report)
        self.assertIn("Unimplemented rows in the top 95% (0).\n\nNone.", report)
        self.put(TARGETS, "Kit/Main\nOther/Main\n")
        self.assertIn("api-docs/Other.json does not exist", self.report_cli(status=3))
        self.assertEqual(output.read_text(), report)

    def test_markdown_report_rejects_nonregular_or_case_ambiguous_destination(self):
        self.usage({"Value": 1})
        docs = self.root / "docs"
        docs.mkdir()
        output = docs / "api-coverage.md"
        other = self.put("outside.md", "keep\n")
        for kind in ("symlink", "fifo", "directory", "case"):
            with self.subTest(kind=kind):
                if kind == "symlink":
                    output.symlink_to(other)
                elif kind == "fifo":
                    os.mkfifo(output)
                elif kind == "directory":
                    output.mkdir()
                else:
                    (docs / "API-coverage.md").touch()
                self.assertIn("api-coverage.md", self.report_cli(status=3))
                if kind == "directory":
                    output.rmdir()
                elif kind == "case":
                    (docs / "API-coverage.md").unlink()
                else:
                    output.unlink()
                self.assertEqual(other.read_text(), "keep\n")
        self.assertEqual(self.report_cli(), "")
        self.assertIn("| Kit | 1 | 1 | 1 | 100.0% | 1/1 | 100.0% |", output.read_text())

    def test_pinned_ios_version_excludes_later_rows_and_overloads(self):
        self.docs(symbol("Value", "struct", availability={"iOS": "26.2.0"}),
                  symbol("Value.new", "property", availability={"iOS": "26.10"}, compileProbe=None),
                  symbol("Value.make()", "method", availability={"iOS": "26.2"}),
                  symbol("Value.make()", "method", availability={"iOS": "27.0"}, compileProbe=None,
                         declaration="func make() -> Other"),
                  symbol("Later", "struct", availability={"iOS": "27.0"}, compileProbe=None))
        self.usage({"Value": 5, "Later": 100}, {"Value.new": 80, "Value.make()": 5, "Later.init()": 60})
        result = self.cli("--complete")
        self.assertEqual(result["total"], 10)
        self.assertEqual(result["top95"], [
            dict(name="Value", count=5, kind="types"),
            dict(name="Value.make()", count=5, kind="members")])
        self.assertEqual(result["rowClasses"]["laterThanOracle"], dict(total=240, rows=[
            dict(name="Later", count=100, kind="types"),
            dict(name="Value.new", count=80, kind="members"),
            dict(name="Later.init()", count=60, kind="members")]))
        self.assertEqual(result["unimplemented"], [])
        self.assertIn("Introduced after the pinned iOS version (excluded): 3 rows, 240 references",
                      self.cli(as_json=False).splitlines())
        self.assertIn("  80  Value.new (members)", self.cli(as_json=False).splitlines())

    def test_population_includes_all_owner_kinds_and_missing_names(self):
        self.docs(symbol("Reference", "class"), symbol("Value", "struct", membersTranscribed=False),
                  symbol("Choice", "enum"), symbol("Contract", "protocol"),
                  symbol("Alias", "typealias"), symbol("Make(_:)", "function"),
                  symbol("Value.Nested", "struct"), symbol("Value.make(_:)", "method"),
                  symbol("String.extensionMember", "method"), symbol("Int.extensionMember", "property"),
                  symbol("Array.extensionMember", "method"))
        self.usage({"Reference": 10, "Value": 8, "Choice": 10, "Contract": 10, "Alias": 10,
                    "Make": 10, "Value.Nested": 10, "String": 999, "Int": 999, "Array": 999},
                   {"Value.make(_:)": 10, "Value.undocumented": 10, ".make(_:)": 30,
                    "String.extensionMember": 999, "Int.extensionMember": 999, "Array.extensionMember": 999},
                   second={"Value": 2})
        result = self.cli("--complete", status=1)
        names = ["Alias", "Choice", "Contract", "Make", "Reference", "Value",
                 "Value.Nested", "Value.make(_:)", "Value.undocumented"]
        self.assertEqual(result["total"], 90)
        self.assertEqual(result["unattributed"], 30)
        self.assertEqual(result["top95"], [dict(name=name, count=10, kind="members" if index >= 7 else "types")
                                           for index, name in enumerate(names)])
        self.assertEqual(result["unimplemented"], [dict(name="Value.undocumented", count=10, kind="members",
                         gaps=[dict(area=None, reason="no api-docs entry")])])

    def test_type_index_is_never_implemented_even_with_a_passing_compile_probe(self):
        probe = "Kit/TypeIndex/compile_indexed"
        self.put("conformance/probes/" + probe + ".swift", "public probe fixture\n")
        self.put("conformance/PASSING.txt", PROBE + "\n" + probe + "\n")
        self.docs(symbol("Value", "struct"),
                  symbol("Indexed", "struct", area="Kit/TypeIndex", compileProbe=probe),
                  symbol("Indexed.member", "property", area="Kit/TypeIndex", compileProbe=probe))
        self.usage({"Indexed": 10, "Value": 10}, {"Indexed.init()": 10, "Indexed.member": 10})
        verdicts = self.put("verdicts.json", json.dumps({"probes": [
            {"id": name, "result": "PASS"} for name in (PROBE, probe)
        ]}))
        reason = "its passing compile probe only establishes a TypeIndex declaration"
        index_gap = dict(area="Kit/TypeIndex", reason=reason)
        for listed in (True, False):
            self.put(TARGETS, "Kit/Main\n" + ("Kit/TypeIndex\n" if listed else ""))
            gaps = [index_gap] if listed else [
                dict(area="Kit/TypeIndex", reason=f"area is not listed in {TARGETS}"), index_gap]
            for arguments in ((), ("--verdicts", verdicts)):
                with self.subTest(listed=listed, arguments=arguments):
                    result = self.cli("--complete", *arguments, status=1)
                    self.assertEqual(result["total"], 40)
                    self.assertEqual(result["top95Count"], 40)
                    self.assertEqual(result["unimplemented"], [
                        dict(name="Indexed", count=10, kind="types", gaps=gaps),
                        dict(name="Indexed.init()", count=10, kind="members", gaps=[index_gap] if listed else [
                            dict(area=None, reason="no api-docs entry")]),
                        dict(name="Indexed.member", count=10, kind="members", gaps=gaps),
                    ])
                    self.assertFalse(result["complete"])

    def test_coregraphics_inventory_retains_foundation_target_listing(self):
        probe = "Foundation/CGFloat/compile_type_CGFloat"
        self.put("conformance/probes/" + probe + ".swift", "public probe fixture\n")
        self.put("conformance/PASSING.txt", probe + "\n")
        self.put(TARGETS, "Foundation/CGFloat\n")
        self.put("api-docs/CoreGraphics.json", json.dumps({"module": "CoreGraphics", "symbols": [
            symbol("CGFloat", "struct", area="CoreGraphics/CGFloat", compileProbe=probe)]}))
        self.usage({"CGFloat": 1})
        self.assertTrue(self.cli("--complete", module="CoreGraphics")["complete"])

    def test_shortest_prefix_stops_at_exact_boundary_and_breaks_ties_by_name(self):
        self.docs(symbol("Value", "struct"), symbol("Value.a", "property"))
        self.usage({"Value": 90}, {"Value.z": 5, "Value.a": 5})
        result = self.cli("--complete")
        self.assertEqual(result["total"], 100)
        self.assertEqual(result["top95Count"], 95)
        self.assertEqual(result["top95"], [dict(name="Value", count=90, kind="types"), dict(name="Value.a", count=5, kind="members")])
        self.assertEqual(result["unimplemented"], [])
        self.assertTrue(result["complete"])

    def test_prefix_crosses_fractional_boundary_with_exact_integer_arithmetic(self):
        count = (1 << 63) - 1
        self.docs(symbol("Value", "struct"), symbol("Value.a", "property"))
        self.usage({"Value": count}, {"Value.a": count // 19 + 1, "Value.z": 1})
        result = self.cli("--complete")
        self.assertEqual(result["top95"], [dict(name="Value", count=count, kind="types"),
                                            dict(name="Value.a", count=count // 19 + 1, kind="members")])
        self.assertEqual(result["top95Count"], count + count // 19 + 1)

    def test_same_spelling_in_both_maps_keeps_both_rows(self):
        self.docs(symbol("Value", "struct"), symbol("Value.option", "typealias"))
        self.usage({"Value.option": 5}, {"Value.option": 5})
        result = self.cli("--complete")
        self.assertEqual(result["total"], 10)
        self.assertEqual(result["top95"], [dict(name="Value.option", count=5, kind="members"),
                                            dict(name="Value.option", count=5, kind="types")])

    def test_empty_population_is_complete(self):
        self.usage({"Foreign": 10}, {".value": 2})
        result = self.cli("--complete")
        self.assertEqual((result["total"], result["top95Count"], result["top95"],
                          result["unimplemented"], result["unattributed"]), (0, 0, [], [], 2))
        self.assertTrue(result["complete"])

    def test_every_current_overload_needs_listing_public_pass_and_no_trap(self):
        nonexistent = "Kit/Main/gone"
        failed = "Kit/Main/fails"
        self.put("conformance/probes/" + failed + ".swift", "public probe fixture\n")
        self.put("conformance/PASSING.txt", PROBE + "\n" + nonexistent + "\n")
        self.docs(symbol("Value", "struct"),
                  symbol("Value.call()", "method", declaration="first"),
                  symbol("Value.call()", "method", declaration="second", area="Kit/Fallback"),
                  symbol("Value.call()", "method", declaration="third", compileProbe=failed,
                         availability={}),
                  symbol("Value.gone", "property", compileProbe=nonexistent),
                  symbol("Value.stub", "property"),
                  symbol("Value.noProbe", "property", compileProbe=None),
                  symbol("Value.retired", "property", deprecated=True, compileProbe=None),
                  symbol("Value.call()", "method", declaration="old", deprecated=True, area="Kit/Old"),
                  symbol("Value.call()", "method", declaration="unavailable",
                         availability={"iOS": None}, area="Kit/Unavailable"))
        self.put("Sources/Other/stubs.swift", 'nashiUnimplemented("Value.stub")\n')
        self.put("Sources/Kit/unrelated.swift", 'NASHI_UNIMPLEMENTED("Unrelated")\n')
        self.usage({"Value": 1}, {f"Value.{name}": 10
                                for name in ("call()", "gone", "stub", "noProbe", "retired")})
        result = self.cli()
        self.assertEqual(result["unimplemented"], [
            dict(name="Value.call()", count=10, kind="members", gaps=[
                dict(area="Kit/Fallback", reason=f"area is not listed in {TARGETS}"),
                dict(area="Kit/Main", reason=f"its compile probe {failed} is not listed in conformance/PASSING.txt")]),
            dict(name="Value.gone", count=10, kind="members", gaps=[
                dict(area="Kit/Main", reason=f"its compile probe {nonexistent} is not a public probe of the tree")]),
            dict(name="Value.noProbe", count=10, kind="members", gaps=[
                dict(area="Kit/Main", reason="api-docs names no compile probe")]),
            dict(name="Value.retired", count=10, kind="members", gaps=[
                dict(area="Kit/Main", reason="api-docs names no compile probe")]),
            dict(name="Value.stub", count=10, kind="members", gaps=[
                dict(area="Kit/Main", reason="an unimplemented trap names Value.stub")]),
        ])
        self.assertFalse(result["complete"])

    def test_text_and_json_completion_status_and_verdicts_override(self):
        self.usage({"Value": 1}, {".value": 2})
        verdicts = self.put("verdicts.json", json.dumps({"probes": [{"id": PROBE, "result": "FAIL"}]}))
        report = self.cli("--verdicts", verdicts, "--complete", status=1, as_json=False)
        self.assertEqual(report.splitlines(), [
            "Kit: 1 attributed references", "Unattributed member references: 2",
            f"Linux verdicts: {verdicts}", "Top 95%: 1 rows, 1 references", "  1  Value (types)",
            "Unimplemented rows in the top 95%: 1", "  1  Value (types)",
            f"    Kit/Main: its compile probe {PROBE} is FAIL",
        ])
        self.put("verdicts.json", json.dumps({"probes": [{"id": PROBE, "result": "PASS"}]}))
        (self.root / "conformance" / "PASSING.txt").unlink()
        self.assertTrue(self.cli("--verdicts", verdicts, "--complete")["complete"])

    def test_reads_only_public_conformance_inputs(self):
        self.usage({"Value": 1})
        guard = """
import os
import runpy
import sys

tool, root, tally = sys.argv[1:]
sys.argv = [tool, "Kit", tally, "--root", root, "--complete", "--json"]
module = runpy.run_path(tool)
judge = module["judge"]
private = [judge.PROBE_DIRS[judge.HOLDOUT], judge.PASSING_FILES[judge.HOLDOUT],
           judge.GOLDEN_DIRS[judge.HOLDOUT]]
private = [os.path.join(root, *parts) for parts in private]

def check(event, args):
    if event not in ("open", "os.listdir", "os.scandir") or not isinstance(args[0], (str, bytes)):
        return
    path = os.path.abspath(os.fsdecode(args[0]))
    if any(path == base or path.startswith(base + os.sep) for base in private):
        raise AssertionError(f"opened a private conformance path: {path}")

sys.addaudithook(check)
sys.exit(module["main"]())
"""
        result = run([sys.executable, "-B", "-c", guard, TOOL, self.root, self.tally])
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(json.loads(result.stdout)["complete"])

    def test_bad_tallies_refuse_to_report(self):
        for count in (0, -1, True, 1.0, float("nan"), float("inf"), 1 << 63):
            with self.subTest(count=count):
                self.usage({"Value": count})
                self.assertIn("tally", self.cli(status=3))
        self.put(self.tally, '{"version":1,"apps":[{"name":"One","types":{"Value":1,"Value":2},"members":{}}]}')
        self.assertIn("tally", self.cli(status=3))
        self.put(self.tally, '{"version":1,"apps":[{"name":"One","types":{},"members":{}},'
                 '{"name":"one","types":{},"members":{}}]}')
        self.assertIn("repeats app", self.cli(status=3))

    def test_missing_source_tree_cannot_establish_the_absence_of_traps(self):
        self.usage({"Value": 1})
        self.assertTrue(self.cli("--complete")["complete"])
        (self.root / "Sources").rmdir()
        self.assertEqual(self.cli("--complete", status=3), "api-usage coverage: Sources is missing\n")

    def test_bare_global_function_checks_all_current_signatures(self):
        self.docs(symbol("Make(_:)", "function"),
                  symbol("Make(value:)", "function", area="Kit/Other"),
                  symbol("Make(old:)", "function", deprecated=True, compileProbe=None))
        self.usage({"Make": 1})
        result = self.cli("--complete", status=1)
        self.assertEqual(result["unimplemented"], [dict(name="Make", count=1, kind="types", gaps=[
            dict(area="Kit/Other", reason=f"area is not listed in {TARGETS}"),
        ])])
        self.put(TARGETS, "Kit/Main\nKit/Other\n")
        self.assertTrue(self.cli("--complete")["complete"])

    def test_global_function_call_checks_all_current_signatures(self):
        self.docs(symbol("Make(_:option:)", "function"),
                  symbol("Make(value:option:)", "function", area="Kit/Other"))
        name = "Make.init(_:)"
        self.usage({}, {name: 1})
        result = self.cli("--complete", status=1)
        row = dict(name=name, count=1, kind="members")
        self.assertEqual(result["top95"], [row])
        self.assertEqual(result["unimplemented"], [dict(row, gaps=[
            dict(area="Kit/Other", reason=f"area is not listed in {TARGETS}"),
        ])])
        self.put(TARGETS, "Kit/Main\nKit/Other\n")
        result = self.cli("--complete")
        self.assertEqual(result["unimplemented"], [])
        self.assertTrue(result["complete"])

    def test_shortened_initializer_and_method_calls_check_documented_entries(self):
        initializer = "Data.init(contentsOf:options:)"
        method = "Timer.scheduledTimer(withTimeInterval:repeats:block:)"
        self.docs(symbol("Data", "struct"), symbol("Timer", "class"),
                  symbol(initializer, "init"), symbol(method, "method"),
                  symbol("Timer.scheduledTimer(repeats:withTimeInterval:block:)", "method",
                         compileProbe=None),
                  symbol("Data.scheduledTimer(withTimeInterval:repeats:block:)", "method",
                         compileProbe=None))
        self.usage({}, {"Data.init(contentsOf:)": 2,
                        "Timer.scheduledTimer(withTimeInterval:repeats:)": 2})
        self.assertTrue(self.cli("--complete")["complete"])

        self.put("Sources/Kit/stubs.swift", f'nashiUnimplemented("{method}")\n')
        result = self.cli("--complete", status=1)
        self.assertEqual(result["unimplemented"], [
            dict(name="Timer.scheduledTimer(withTimeInterval:repeats:)", kind="members", count=2, gaps=[
                dict(area="Kit/Main", reason=f"an unimplemented trap names {method}"),
            ]),
        ])

    def test_fallback_checks_all_candidates_with_labels_in_order(self):
        self.docs(symbol("Value", "struct"),
                  symbol("Value.call(first:option:last:)", "method"),
                  symbol("Value.call(first:last:completion:)", "method", area="Kit/Other"))
        name = "Value.call(first:last:)"
        self.usage({}, {name: 1})
        result = self.cli("--complete", status=1)
        self.assertEqual(result["unimplemented"], [
            dict(name=name, kind="members", count=1, gaps=[
                dict(area="Kit/Other", reason=f"area is not listed in {TARGETS}"),
            ]),
        ])
        self.put(TARGETS, "Kit/Main\nKit/Other\n")
        self.assertTrue(self.cli("--complete")["complete"])

    def test_exclusions_precede_prefix_and_deprecated_entries_are_judged(self):
        self.docs(symbol("Value", "struct"),
                  symbol("Rect", "struct", availability={"iOS": None}),
                  symbol("Size", "struct", availability={"iOS": None}, deprecated=True),
                  symbol("Value.old()", "method", deprecated=True),
                  symbol("Value.old()", "method", declaration="unavailable overload",
                         availability={"iOS": None}, compileProbe=None),
                  symbol("Value.tail", "property", compileProbe=None))
        self.usage({"Value": 90, "Rect": 200, "Size": 100},
                   {"Value.old()": 5, "Value.tail": 5})
        result = self.cli("--complete")
        old = dict(name="Value.old()", kind="members", count=5)
        self.assertEqual(result["top95"], [dict(name="Value", kind="types", count=90), old])
        self.assertEqual((result["total"], result["top95Count"]), (100, 95))
        self.assertEqual(result["rowClasses"]["unavailable"], dict(total=300, rows=[
            dict(name="Rect", kind="types", count=200), dict(name="Size", kind="types", count=100),
        ]))
        self.assertEqual(result["rowClasses"]["deprecatedOnly"], dict(total=5, rows=[old]))
        self.assertEqual(self.cli("--complete", as_json=False).splitlines()[-5:], [
            "Unavailable on iOS (excluded): 2 rows, 300 references",
            "  200  Rect (types)", "  100  Size (types)",
            "Judged by deprecated entries: 1 rows, 5 references", "  5  Value.old() (members)",
        ])

    def test_foreign_alias_members_are_excluded_but_module_alias_members_are_judged(self):
        self.docs(symbol("Value", "struct"),
                  symbol("External", "typealias", declaration="typealias External = Swift.Double"),
                  symbol("Indirect", "typealias", declaration="typealias Indirect = External"),
                  symbol("Local", "typealias", declaration="typealias Local = Kit.Value"))
        self.usage({"External": 10}, {"External.init(_:)": 50, "Indirect.init(_:)": 25, "Local.init()": 10})
        result = self.cli("--complete")
        local = dict(name="Local.init()", kind="members", count=10)
        self.assertEqual(result["top95"], [dict(name="External", kind="types", count=10), local])
        self.assertEqual(result["total"], 20)
        self.assertEqual(result["rowClasses"]["foreignAliasMembers"], dict(total=75, rows=[
            dict(name="External.init(_:)", kind="members", count=50),
            dict(name="Indirect.init(_:)", kind="members", count=25),
        ]))
        self.assertEqual(result["rowClasses"]["typeFallback"], dict(total=10, rows=[local]))

    def test_missing_members_of_unavailable_types_are_excluded(self):
        self.docs(symbol("Rect", "struct", availability={"iOS": None}),
                  symbol("Rect", "typealias", availability={"iOS": None}),
                  symbol("Value", "struct", compileProbe=None),
                  symbol("Value", "typealias", availability={"iOS": None}),
                  symbol("Unknown", "struct", availability={}, membersTranscribed=False))
        self.usage({}, {"Rect.init(x:y:width:height:)": 200, "Value.init()": 10,
                        "Unknown.member": 10})
        result = self.cli("--complete", status=1)
        rect = dict(name="Rect.init(x:y:width:height:)", kind="members", count=200)
        value = dict(name="Value.init()", kind="members", count=10)
        unknown = dict(name="Unknown.member", kind="members", count=10)
        self.assertEqual((result["total"], result["top95Count"]), (20, 20))
        self.assertEqual(result["top95"], [unknown, value])
        self.assertEqual(result["rowClasses"]["unavailable"], dict(total=200, rows=[rect]))
        self.assertEqual(result["rowClasses"]["typeFallback"], dict(total=10, rows=[value]))
        self.assertEqual(result["rowClasses"]["noMemberEntry"], dict(total=10, rows=[unknown]))
        self.assertEqual(result["unimplemented"], [
            dict(unknown, gaps=[dict(area=None, reason="no api-docs entry")]),
            dict(value, gaps=[dict(area="Kit/Main", reason="api-docs names no compile probe")]),
        ])
        self.assertEqual(self.cli("--complete", status=1, as_json=False).splitlines()[-6:], [
            "Unavailable on iOS (excluded): 1 rows, 200 references",
            "  200  Rect.init(x:y:width:height:) (members)",
            "Judged by their type entries: 1 rows, 10 references", "  10  Value.init() (members)",
            "Missing member entry without an eligible type fallback: 1 rows, 10 references",
            "  10  Unknown.member (members)",
        ])

    def test_missing_members_follow_their_type_verdict_only_with_eligible_entries(self):
        self.docs(symbol("Value", "struct"),
                  symbol("Value.Nested", "struct", compileProbe=None, membersTranscribed=True),
                  symbol("Unlisted", "struct", area="Kit/Other"),
                  symbol("Untranscribed", "class", membersTranscribed=False))
        self.usage({}, {"Value.init()": 10, "Value.Nested.init()": 10,
                        "Unlisted.member": 10, "Untranscribed.member": 10})
        result = self.cli("--complete", status=1)
        unlisted = dict(name="Unlisted.member", kind="members", count=10)
        untranscribed = dict(name="Untranscribed.member", kind="members", count=10)
        nested = dict(name="Value.Nested.init()", kind="members", count=10)
        value = dict(name="Value.init()", kind="members", count=10)
        self.assertEqual(result["top95"], [unlisted, untranscribed, nested, value])
        self.assertEqual(result["rowClasses"]["typeFallback"], dict(total=20, rows=[nested, value]))
        self.assertEqual(result["rowClasses"]["noMemberEntry"], dict(total=20, rows=[unlisted, untranscribed]))
        self.assertEqual(result["unimplemented"], [
            dict(unlisted, gaps=[dict(area=None, reason="no api-docs entry")]),
            dict(untranscribed, gaps=[dict(area=None, reason="no api-docs entry")]),
            dict(nested, gaps=[dict(area="Kit/Main", reason="api-docs names no compile probe")]),
        ])
        self.assertEqual(self.cli("--complete", status=1, as_json=False).splitlines()[-6:], [
            "Judged by their type entries: 2 rows, 20 references",
            "  10  Value.Nested.init() (members)", "  10  Value.init() (members)",
            "Missing member entry without an eligible type fallback: 2 rows, 20 references",
            "  10  Unlisted.member (members)", "  10  Untranscribed.member (members)",
        ])

    def test_invalid_type_alias_declaration_refuses_to_report(self):
        self.docs(symbol("Alias", "typealias", declaration="struct Alias {}"))
        self.usage({}, {"Alias.init()": 1})
        self.assertIn("invalid API-docs type alias declaration: struct Alias {}",
                      self.cli(status=3))

    def test_invalid_members_transcribed_refuses_to_report(self):
        self.docs(symbol("Value", "struct", membersTranscribed="false"))
        self.usage({}, {"Value.init()": 1})
        self.assertEqual(self.cli(status=3), "api-usage coverage: api-docs/Kit.json: Value: "
                                             "membersTranscribed must be true or false\n")

    def test_target_file_rejects_missing_malformed_and_duplicate_inputs(self):
        self.usage({"Value": 1})
        path = self.root / TARGETS
        for text in (None, "Kit/Main", "Kit/Main\nKit/Main\n", "Kit/Main\nkit/main\n",
                     "Kit/Main \n"):
            with self.subTest(text=text):
                path.unlink(missing_ok=True)
                if text is not None:
                    self.put(path, text)
                self.assertIn(TARGETS, self.cli(status=3))

    def test_tally_requires_regular_file_with_exact_case_and_allows_hidden_name(self):
        self.assertIn("tally", self.cli(status=3))
        self.tally.mkdir()
        self.assertIn("directory", self.cli(status=3))
        self.tally.rmdir()
        os.mkfifo(self.tally)
        self.assertIn("FIFO", self.cli(status=3))
        self.tally.unlink()
        target = self.put("other.json", "{}")
        self.tally.symlink_to(target)
        self.assertIn("symbolic link", self.cli(status=3))
        self.tally.unlink()
        self.put("Usage.json", "{}")
        self.assertIn("letter case", self.cli(status=3))
        self.tally = self.root / ".usage.json"
        self.usage({"Value": 1})
        self.assertTrue(self.cli("--complete")["complete"])


class RunTests(unittest.TestCase):
    """tools/api-usage/run in a worktree that holds none, some or all of the clones."""

    def arguments(self, cloned, *arguments):
        """What the program is given in a worktree with the clones of `cloned`, of alpha and beta in the main checkout."""
        with tempfile.TemporaryDirectory(prefix="nashi-api-usage-run-") as scratch:
            main, item = Path(scratch).resolve() / "main", Path(scratch).resolve() / "item"
            for path, text in (("tools/api-usage/run", (TOOL.parent / "run").read_text()),
                               ("harness/env.sh", "swift() { :; }\n"), ("apps/PINS.json", "{}\n"), (".gitignore", "src/\n")):
                (main / path).parent.mkdir(parents=True, exist_ok=True)
                (main / path).write_text(text)
            git = ["git", "-C", str(main), "-c", "user.name=t", "-c", "user.email=t@example.com"]
            for command in (["init", "-q"], ["add", "tools", "harness", "apps", ".gitignore"], ["commit", "-qm", "tree"],
                            ["worktree", "add", "-q", "--detach", str(item)]):
                subprocess.run(git + command, check=True, capture_output=True, timeout=60)
            for root, names in ((main, ("alpha", "beta")), (item, cloned)):
                for name in names:
                    (root / "apps" / name / "src").mkdir(parents=True)
            program = item / ".build/debug/api-usage"
            program.parent.mkdir(parents=True)
            program.write_text('#!/bin/sh\nprintf "%s\\n" "$@"\n')
            program.chmod(0o755)
            done = subprocess.run(["bash", str(item / "tools/api-usage/run"), *arguments], cwd=item,
                                  capture_output=True, text=True, timeout=60)
            self.assertEqual(done.returncode, 0, done.stderr)
            return done.stdout.replace(str(main), "MAIN").splitlines()

    def test_a_check_with_some_of_the_clones_tallies_those_of_the_main_checkout(self):
        check = ["--check", "docs/api-usage.md"]
        self.assertEqual(self.arguments(["alpha"], *check), ["--apps", "MAIN/apps", *check])
        self.assertEqual(self.arguments([], *check), check)
        self.assertEqual(self.arguments(["alpha", "beta"], *check), check)

    def test_only_the_plain_check_is_redirected(self):
        for arguments in (["--out", "x.md"], ["--check", "x.md", "--apps", "apps"]):
            self.assertEqual(self.arguments(["alpha"], *arguments), arguments)


if __name__ == "__main__":
    unittest.main()
