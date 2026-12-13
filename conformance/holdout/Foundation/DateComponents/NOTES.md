<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/DateComponents holdout notes

- 2026-12-13. A local run (`tools/conform --holdout --filter Foundation/DateComponents --no-write`,
  Linux target) reported a mismatch against an existing golden of this set, besides the new probes
  that have no golden yet. The probe author did not identify which probe or why: the comparison of
  the protected goldens with the local results was refused by the permission check. Nothing was
  changed because of it.
- The probes added on this date cover behaviors that public probes also observe, with other inputs.
