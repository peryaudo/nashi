<!-- SPDX-License-Identifier: Apache-2.0 -->
# Timeout test verification

Each delayed run held the stand-in for five seconds before the signal that lets the
test proceed. The first six delayed comparisons and missing-signal checks are
recorded in commit `eaa2853988`. The last comparison delayed the fake Claude
answer after it launched the three processes, so the runner could first classify
them only after the old three-second lifetime had elapsed.

| Test | Old form with delay | Sign-based form with delay | Loaded passes |
| --- | --- | --- | ---: |
| `test_a_trial_that_takes_too_long_is_given_up` | Failed | Passed | 10 |
| `test_worker_limit_kills_a_child_that_created_a_new_session` | Failed | Passed | 10 |
| `test_judge_reports_deadline_failures_with_captured_output` | Failed | Passed | 10 |
| `test_eight_hour_command_limit_and_run_log_read_by_the_profiler` | Failed | Passed | 10 |
| `test_every_process_of_a_left_tree_is_ended_and_named` | Failed | Passed | 10 |
| `test_a_hung_process_is_killed_with_what_it_started` | Failed | Passed | 10 |
| `test_a_record_that_a_process_began_after_or_that_names_no_starters_ends_nothing` | Failed with `fresh: True` | Passed | 10 |

All seven cases ran in each loaded round with one busy Python process pinned
to each of 32 available processors. The last case passed ten more loaded
rounds after the missing-signal cleanup was added. It uses a PID file descriptor to
observe the exit of the original `fresh` process even if the runner reaps it
before the observers are scheduled. The observers announce readiness after
opening that descriptor. The stale observer backdates its PID file before it
announces readiness. Suppressing the readiness signal and substituting a
two-second patience period for that check failed in 2.20 seconds with
`no ready sign from fresh`.

For the fallback check, the alarm was shortened to five seconds and the fake
Claude answer waited for `fresh/finished` before returning. The original
assertion failed with `fresh: True`. With its normal alarm and the runner
ending it, the test passed on its own and in ten more rounds on 32 busy
processors.

## Prelanding cost

Processor time is the sum of user and system time from `/usr/bin/time`.
The full hang-limit scan took 5.48 seconds before skipping strings that
cannot contain a numeric limit. It took 3.30 and 5.84 seconds on later runs,
so prelanding scans the changed test files. `make check` scans the entire
tree. The selection tests verified that the prelanding self-tests still
run in the full check.

| Tree rule or related test | Processor seconds | Prelanding |
| --- | ---: | --- |
| `test_hang_limits.py` | 1.36 for changed test files | Added |
| `test_found_tests.py` | 0.89 | Added |
| `test_holdout_names_check.py` | 8.90 | Over the per-test budget |
| `test_api_docs_merge.py` | 11.54 at the 30-second experiment cutoff | Over the per-test budget |
| `test_thirdparty_similarity.py` | 34.60 at the 45-second experiment cutoff | Over the per-test budget |
| `test_private_text.py` | 34.71 | Over the per-test budget |
| `test_appends_merge.py` | 118.13 | Over the per-test budget |
| `test_appends_to_tests.py` | 18.29 | Over the per-test budget |
| `test_check.py` | 10.85 | Over the per-test budget |
| `test_scenario_assets.py` | 8.22 | Over the per-test budget |
| `test_findings_holdout.py` | 38.35 | Over the per-test budget |
| `test_adr_number.py` | 3.06 | Exercises lock contention between concurrent callers |

The new entries add 2.25 seconds of processor time for this item. Using the existing
measurements in `tools/check`, the total is about 27 seconds apart from the
documented `test_record_files.py` exception.
