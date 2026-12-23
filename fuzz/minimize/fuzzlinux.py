# SPDX-License-Identifier: Apache-2.0
"""The Linux side of the differential fuzzers (PROMPT.md §7.7), for tools/conform, which is the
one program that runs probes on Linux: the interpreter of a module, and its generator, are built
as probes of the stage by the Linux probe runner and run on a batch that the host is handed at
run time, so no case needs a build of its own. Also the judging of the regression cases under
conformance/regressions/, which `make conform` always runs.

fuzz/minimize/README.md states the formats; conformance/ProbeKit/Linux/README.md the runner.
"""
import importlib.util
import os
import sys

sys.dont_write_bytecode = True
import fuzzlib  # noqa: E402
import runner  # noqa: E402  (conformance/ProbeKit/Linux, on the path of tools/conform)
import target  # noqa: E402

AREA = "Fuzz"
INTERPRETER = "Interpreter"
GENERATOR = "Generator"
# One launch runs a whole batch, so a batch gets what a probe gets for itself, many times over.
DEFAULT_TIMEOUT = 360.0
MAX_GENERATED = 1000
TARGET_MODULES = frozenset({"Foundation", "CoreGraphics", "CoreText"})
TARGET_OUT = (".build", "nashi-target")
TARGET_WITHOUT = tuple(name for name, group in target.PROBE_SETS.items() if group not in target.TARGET_SETS)


class FuzzRunner(runner.Runner):
    """The probe runner with the tree of one fuzzer in place of the probe tree: the probes are
    fuzz/<Module>/Interpreter.swift and, when there is one, fuzz/<Module>/Generator.swift, as
    <Module>/Fuzz/Interpreter and <Module>/Fuzz/Generator. The lock, the stage, the build, and
    the self-check are the runner's; what it keeps of a run lies below .build/conform/fuzz/<Module>,
    apart from what it keeps of the probes of the tree."""

    def __init__(self, root, module, **options):
        self.on_target = module in TARGET_MODULES
        if self.on_target:
            options.setdefault("host", os.path.join(root, *TARGET_OUT, "probes", "bin", "ProbeHost"))
        super().__init__(root, **options)
        if self.on_target:
            self.kind = "target"
            self.stage_parts = TARGET_OUT + ("stage",)
            self.stage = os.path.join(self.root, *self.stage_parts)
        self.module = module
        self.sealed_parts = self.work_parts + ("fuzz", module)
        self.sealed = os.path.join(self.root, *self.sealed_parts)
        self.results = os.path.join(self.sealed, "results")
        self.public_results = self.results
        self.input_path = os.path.join(self.sealed, "input.json")
        self.sources = []
        self.last_log = ""
        self.tasks = []
        self.answers = None

    def settle(self, prefix, kinds, timeout, modules=None):
        # The non-slot build sees both stages. Clear a stale stage while holding the common
        # runner lock, which also guards ordinary conformance runs.
        if self.real_build and self.on_target:
            runner.Runner(self.root).unstage()
        return super().settle(prefix, kinds, timeout, modules)

    def own_probes(self, without=()):
        return super().own_probes(TARGET_WITHOUT if self.on_target else without)

    def self_check(self, own, token, timezone, without=()):
        return super().self_check(own, token, timezone, TARGET_WITHOUT if self.on_target else without)

    def stage_targets(self):
        return None if self.on_target else super().stage_targets()

    def write_stage(self, probes):
        if self.on_target:
            relative = ("conformance", "ProbeKit", "Linux", "Stage", "Stage.swift")
            try:
                source = runner.read_regular(os.path.join(self.root, *relative), "/".join(relative))
            except ValueError as error:
                raise runner.Stop(runner.FAILED, str(error))
            self.replace(os.path.join(self.own(self.stage_parts), "Stage.swift"), source)
        return super().write_stage(probes)

    def bases(self, probe):
        return (self.results,)

    def source_path(self, name):
        return os.path.join(self.root, "fuzz", self.module, name + ".swift")

    def discover(self):
        self.sources = []
        for name in (GENERATOR, INTERPRETER):
            path = self.source_path(name)
            if name == GENERATOR and not os.path.lexists(path):
                continue
            identifier = "%s/%s/%s" % (self.module, AREA, name)
            try:
                source = runner.read_regular(path, os.path.relpath(path, self.root))
            except ValueError as error:
                raise runner.Stop(runner.UNUSABLE, str(error))
            self.sources.append(runner.Probe(identifier, False, "probe_" + identifier.replace("/", "_"), source))
        return list(self.sources)

    def host_environment(self, timezone):
        environment = super().host_environment(timezone)
        environment[fuzzlib.INPUT_VARIABLE] = self.input_path
        return environment

    def host_process(self, parts, token, timeout, timezone, classes, batch):
        answer = super().host_process(parts, token, timeout, timezone, classes, batch)
        self.last_log = answer[3]
        return answer

    def once(self, probe, given, launch):
        """One launch of the host for one of the fuzzer's probes on one input. Returns the status."""
        self.replace(self.input_path, fuzzlib.encode(given))
        probe.status, probe.detail, probe.trap, probe.document = None, "", None, None
        self.last_log = ""
        launch([probe])
        return probe.status

    def launch(self, probes, token, timeout, timezone, classes, parts=None, strict=False):
        if parts is not None:  # the self-check
            return super().launch(probes, token, timeout, timezone, classes, parts, strict)
        for probe in self.sources:
            if probe.status == "build_error":
                raise runner.Stop(runner.FAILED, "%s does not compile:\n%s" % (os.path.relpath(self.source_path(probe.id.split("/")[2]), self.root), probe.detail))
        named = {probe.id.split("/")[2]: probe for probe in probes}
        launch = lambda batch: runner.Runner.launch(self, batch, token, timeout, timezone, classes)
        answers = []
        for task in self.tasks:
            batch = task.get("batch")
            if batch is None:
                if GENERATOR not in named:
                    raise runner.Stop(runner.UNUSABLE, "%s is not there, so no case can be generated" % os.path.relpath(self.source_path(GENERATOR), self.root))
                batch = self.generate(named[GENERATOR], task["seeds"], launch)
            if task.get("refused"):
                # A task of a self-check: the interpreter must refuse this batch, not run it.
                try:
                    self.interpret(named[INTERPRETER], batch, launch)
                    answers.append((batch, None))
                except runner.Stop as stop:
                    answers.append((batch, {"refused": stop.message}))
            else:
                answers.append((batch, self.interpret(named[INTERPRETER], batch, launch)))
        self.answers = answers

    def ended(self, probe):
        """What the host printed in the probe it ended in, and Stop when that was a refusal of
        its input: an input the fuzzer cannot run is a failure of the fuzzer, never a result."""
        log = runner.since_start(self.last_log, probe.id)
        if fuzzlib.UNUSABLE_INPUT in log or fuzzlib.UNUSABLE_INPUT in probe.detail:
            refusal = [line for line in (log + "\n" + probe.detail).splitlines() if fuzzlib.UNUSABLE_INPUT in line]
            raise runner.Stop(runner.FAILED, "%s refused its input: %s" % (probe.id, runner.one_line(refusal[0])[:1000]))
        return log

    def generate(self, probe, seeds, launch):
        start, count = seeds
        status = self.once(probe, {"fuzz": fuzzlib.FORMAT, "module": self.module, "generate": {"start": start, "count": count}}, launch)
        if status != "ok":
            self.ended(probe)
            raise runner.Stop(runner.FAILED, "the generator of %s did not finish (%s):\n%s" % (self.module, status, probe.detail))
        try:
            records = fuzzlib.case_records(probe.document, "the generator's document")
            cases = [records["s%d" % seed]["value"] for seed in range(start, start + count)]
            if len(records) != count:
                raise fuzzlib.Unusable("the generator recorded %d cases for %d seeds" % (len(records), count))
            batch = fuzzlib.check_batch({"fuzz": fuzzlib.FORMAT, "module": self.module, "cases": cases}, self.module, "what the generator recorded")
            if [case["id"] for case in cases] != ["s%d" % seed for seed in range(start, start + count)]:
                raise fuzzlib.Unusable("the generator gave a case another id than its seed's")
        except KeyError as error:
            raise runner.Stop(runner.FAILED, "the generator recorded no case for the seed %s" % str(error).strip("'s"))
        except fuzzlib.Unusable as error:
            raise runner.Stop(runner.FAILED, str(error))
        return batch

    def interpret(self, probe, batch, launch):
        """The outcome of every case of the batch. A case that ends the host takes no other case
        with it: the marker the interpreter printed last names it, and the host is launched again
        for the others."""
        pending = list(batch["cases"])
        outcomes = {}
        while True:
            status = self.once(probe, {"fuzz": fuzzlib.FORMAT, "module": self.module, "cases": pending}, launch)
            if status == "ok":
                try:
                    records = fuzzlib.case_records(probe.document, "the interpreter's document")
                except fuzzlib.Unusable as error:
                    raise runner.Stop(runner.FAILED, str(error))
                if set(records) != {case["id"] for case in pending}:
                    raise runner.Stop(runner.FAILED, "the interpreter of %s recorded other cases than it was given" % self.module)
                outcomes.update({identifier: {"status": fuzzlib.OK, "record": record} for identifier, record in records.items()})
                return outcomes
            if status not in fuzzlib.LINUX_ENDED:
                raise runner.Stop(runner.FAILED, "the interpreter of %s was not run (%s)" % (self.module, status))
            log = self.ended(probe)
            last = fuzzlib.last_case(log)
            if last is None or last not in {case["id"] for case in pending}:
                raise runner.Stop(runner.FAILED, "the interpreter of %s ended the host (%s) in no case of its batch:\n%s" % (self.module, status, probe.detail))
            outcome = {"status": status, "detail": probe.detail}
            if status == "trap":
                outcome["trap"] = probe.trap
            outcomes[last] = outcome
            pending = [case for case in pending if case["id"] != last]

    def fuzz(self, tasks, timeout=DEFAULT_TIMEOUT):
        """Builds the fuzzer once and carries out the tasks in order: {"batch"} runs a batch,
        {"seeds": (start, count)} the cases of those seeds, which it generates first. Returns the
        batch and the outcomes by case id of each task, and the SHA-256 of the interpreter's source."""
        self.tasks, self.answers = list(tasks), None
        # A session of the merge queue judges results again without running; a batch is always run.
        session = os.environ.pop(runner.SESSION, None)
        try:
            self.run(prefix=None, kinds=(runner.PUBLIC,), timeout=timeout).close()
        finally:
            if session is not None:
                os.environ[runner.SESSION] = session
        if self.answers is None:
            raise runner.Stop(runner.FAILED, "the run of the fuzzer of %s ended without running its batch" % self.module)
        interpreter = [probe for probe in self.sources if probe.id.endswith("/" + INTERPRETER)][0]
        return self.answers, interpreter.digest


def seeds(start, count):
    if type(start) is not int or type(count) is not int or not 0 <= start <= fuzzlib.MAX_SEED or not 1 <= count <= MAX_GENERATED:
        raise fuzzlib.Unusable("the seeds are a start of 0...2^62 and a count of 1...%d" % MAX_GENERATED)
    return start, count


def module_name(module):
    if not isinstance(module, str) or not fuzzlib.MODULE.match(module):
        raise fuzzlib.Unusable("%r is not a module name" % (module,))
    return module


def run(root, module, batch=None, seed_range=None, timeout=DEFAULT_TIMEOUT, **options):
    """What `tools/conform --fuzz` prints: {"fuzz", "module", "source_sha256", "batch", "cases"}."""
    module_name(module)
    if (batch is None) == (seed_range is None):
        raise fuzzlib.Unusable("a fuzz run takes a batch or a range of seeds")
    task = {"batch": fuzzlib.check_batch(batch, module)} if batch is not None else {"seeds": seeds(*seed_range)}
    answers, digest = FuzzRunner(root, module, **options).fuzz([task], timeout=timeout)
    return {"fuzz": fuzzlib.FORMAT, "module": module, "source_sha256": digest, "batch": answers[0][0], "cases": answers[0][1]}


def check(root, module, timeout=DEFAULT_TIMEOUT, **options):
    """The self-check of a module's fuzzer (`tools/conform --fuzz <Module> --check`): no oracle
    judges a generator or an interpreter, so fuzz/<Module>/check.py states tasks for them, as
    `TASKS`, and says with `verify(answers)` what is wrong with what they gave; one build runs
    them all. Returns the list of problems, empty when the fuzzer does what its README says."""
    path = os.path.join(root, "fuzz", module_name(module), "check.py")
    try:
        fuzzlib.read_regular(path, "fuzz/%s/check.py" % module)
        spec = importlib.util.spec_from_file_location("nashi_fuzz_check_%s" % module, path)
        checks = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(checks)
        tasks = [dict(task) for task in checks.TASKS]
        for task in tasks:
            if "batch" in task:
                fuzzlib.check_batch(task["batch"], module)
            else:
                task["seeds"] = seeds(*task["seeds"])
    except fuzzlib.Unusable:
        raise
    except Exception as error:
        raise fuzzlib.Unusable("fuzz/%s/check.py cannot be used (%s: %s)" % (module, type(error).__name__, error))
    answers, _ = FuzzRunner(root, module, **options).fuzz(tasks, timeout=timeout)
    return list(checks.verify(answers))


# ---- regression cases ----

def regression_modules(root):
    """The modules that have regression cases, each with its cases by name. Anything below
    conformance/regressions that is not <Module>/<name>.json, a real directory holding real
    files, is Unusable: a case that dropped out would never be run."""
    top = os.path.join(root, "conformance", "regressions")
    if not os.path.lexists(top):
        return {}
    modules = {}
    for module in sorted(listed(top, "conformance/regressions")):
        directory = os.path.join(top, module)
        where = "conformance/regressions/%s" % module
        if os.path.islink(directory) or not os.path.isdir(directory) or not fuzzlib.MODULE.match(module):
            raise fuzzlib.Unusable("%s is not the directory of a module's regression cases" % where)
        cases = {}
        for name in sorted(listed(directory, where)):
            what = "%s/%s" % (where, name)
            if not name.endswith(".json") or not fuzzlib.CASE_ID.match(name[:-len(".json")]):
                raise fuzzlib.Unusable("%s is not a regression case <case id>.json" % what)
            if any(other != name and other.casefold() == name.casefold() for other in cases):
                raise fuzzlib.Unusable("%s differs from another case only in letter case" % what)
            document = fuzzlib.loads(fuzzlib.read_regular(os.path.join(directory, name), what), what)
            expected = document.get("expected") if isinstance(document, dict) else None
            if not isinstance(document, dict) or document.get("regression") != fuzzlib.REGRESSION_FORMAT or document.get("module") != module \
                    or not isinstance(expected, dict) or set(expected) != {"kind", "value"}:
                raise fuzzlib.Unusable("%s is not a regression case of format %d for the module %s" % (what, fuzzlib.REGRESSION_FORMAT, module))
            fuzzlib.check_case(document.get("case"), "the case of %s" % what)
            cases[name] = document
        if cases:
            modules[module] = {name[:-len(".json")]: document for name, document in cases.items()}
    return modules


def listed(directory, what):
    """The entries of a directory that are not hidden."""
    if os.path.islink(directory) or not os.path.isdir(directory):
        raise fuzzlib.Unusable("%s is not a directory" % what)
    try:
        return [name for name in os.listdir(directory) if not name.startswith(".")]
    except OSError as error:
        raise fuzzlib.Unusable("%s cannot be listed (%s)" % (what, type(error).__name__))


def judge_regressions(root, prefix=None, timeout=DEFAULT_TIMEOUT, **options):
    """Runs the regression cases of every module under the filter on Linux and compares what each
    recorded with what the simulator recorded when the case was minimized. Returns one entry
    {"id", "result", "details"} for each case, PASS or FAIL."""
    wanted = None if prefix is None else prefix.split("/")[0]
    entries = []
    modules = sorted((module, cases) for module, cases in regression_modules(root).items() if wanted is None or module == wanted)
    for module, _ in modules:  # before anything is built: a case that cannot be run is not passed over
        relative = "fuzz/%s/%s.swift" % (module, INTERPRETER)
        try:
            fuzzlib.read_regular(os.path.join(root, relative), relative)
        except fuzzlib.Unusable as error:
            raise fuzzlib.Unusable("the module %s has regression cases, and the interpreter that runs them cannot be read: %s" % (module, error))
    for module, cases in modules:
        batch = {"fuzz": fuzzlib.FORMAT, "module": module,
                 "cases": [{"id": name, "ops": document["case"]["ops"]} for name, document in sorted(cases.items())]}
        outcomes = run(root, module, batch=batch, timeout=timeout, **options)["cases"]
        for name, document in sorted(cases.items()):
            details = fuzzlib.differences({"status": fuzzlib.OK, "record": document["expected"]}, outcomes[name], module)
            if outcomes[name]["status"] != fuzzlib.OK:
                details += outcomes[name]["detail"].splitlines()[-5:]
            entries.append({"id": "%s/%s" % (module, name), "result": "FAIL" if details else "PASS", "details": details})
    return entries
