# Verification of the Lean proofs

The project states and proves non-freeness for every rational $q$ with $0<|q|<4$. This report records the checks on the Lean project. It makes no claim of journal review or of priority.

## Automated verification on the main branch

The [GitHub Actions workflow](.github/workflows/verify.yml) runs on branch pushes, pull requests and manual dispatch. Each job starts with a fresh Ubuntu checkout and read-only repository permissions. It verifies the Elan installer digest, reads the pinned Lean toolchain and downloads cached builds for the mathlib imports and their dependencies. It builds this project's Lean modules from source.

[Statement.lean](Statement.lean) depends only on mathlib. [Audit.lean](Audit.lean#L5-L7) checks that the three published proofs have those exact types. Both files are part of the default `lake build`. The [verification script](verify.py) screens project Lean files for placeholders and explicit axiom declarations and checks the transitive axiom reports for all 22 original declarations and the three new interface theorems. Every report must contain exactly `propext`, `Classical.choice` and `Quot.sound`. The source screen is a conservative text check and can flag a word in a comment.

To run the full verification locally with Git, Elan and Python 3.10 or later, use the following command from a checkout of `main`.

```sh
lake exe cache get && lake env python3 verify.py --kernels
```

The script invokes `lake build` and checks the audit output before exporting the eight original targets for the six replays described below. [Select a run](https://github.com/wingsyuyi-satori/lyndon-ullman/actions/workflows/verify.yml) to see the current status.

The [archived Linux transcript](verification/ci-linux.txt) preserves the verification step from [GitHub Actions run 48959005510](https://github.com/wingsyuyi-satori/lyndon-ullman/actions/runs/48959005510/job/150583589447) at [commit 60d2de8](https://github.com/wingsyuyi-satori/lyndon-ullman/commit/60d2de84e4f8b31a30950f653a0208a718d7f324). It includes all 25 axiom reports and the six replay results. The export has the same SHA-256 digest as the original Windows run. The transcript is a snapshot of that commit. The README badge follows the latest push to `main`.

## Original v1.0.0 verification

The [release tag](https://github.com/wingsyuyi-satori/lyndon-ullman/tree/v1.0.0) predates the separate statement file and CI. The archived build, audit and replay logs below describe that release. Its proof sources and dependency pins are unchanged.

The first three `example` declarations in the [original audit](https://github.com/wingsyuyi-satori/lyndon-ullman/blob/v1.0.0/Audit.lean#L11-L30) restate the expected interfaces without project-specific definitions in their types. Lean must accept the supplied theorem at each of those types.

1. [`LU.kim_koberda`](LyndonUllman/Normalization.lean#L69) uses the lower shear with entry $1$ and the upper shear with entry $q$, as elements of $\mathrm{SL}_2(\mathbb C)$. It concludes that their generated subgroup is not an abstract free group.
2. [`LU.lyndon_ullman_matrices`](LyndonUllman.lean#L24) uses the lower shear with entry $q$ and the upper shear with entry $1$ over the rationals. It gives the same abstract group conclusion.
3. [`LU.lyndon_ullman_explicit`](LyndonUllman/Theorem.lean#L79) quantifies over every homomorphism from `FreeGroup Bool` with the two displayed rational generator values. It supplies an element different from the identity that maps to the identity.

[FreeGroupQ.lean](LyndonUllman/FreeGroupQ.lean) constructs the canonical homomorphism and verifies both generator values. [Abstract.lean](LyndonUllman/Abstract.lean) proves the Hopfian property used in the passage to abstract non-freeness. Neither a finite-index hypothesis nor a conjectural input appears in the statements or the axiom report.

## Environment

| Component | Pinned revision |
| --- | --- |
| [Lean 4.35.0](https://github.com/leanprover/lean4/releases/tag/v4.35.0) | `eb6cafb7290e8bd5f2937522d8d804f58f02bafc` |
| [mathlib v4.35.0](https://github.com/leanprover-community/mathlib4/releases/tag/v4.35.0) | `56a005855ea17e0b0958f73ec801ae140b0a1679` |
| All nine package revisions, including mathlib | [lake-manifest.json](lake-manifest.json) |

The recorded run used the official Windows x86-64 Lean release. All nine package checkouts matched the manifest. The project modules were built from source, including a second run in an empty project build directory. The runs shared the pinned third-party packages and precompiled mathlib dependencies. They did not independently bootstrap the compiler or build all of mathlib from source.

## Reproduce the Lean checks

Run these commands at the root of a fresh checkout of tag `v1.0.0`. Use Git and [Elan](https://github.com/leanprover/elan). The first run needs access to the toolchain and the pinned packages. The cache command fetches precompiled dependencies and can be omitted if these are available locally.

```sh
lean --version
lake exe cache get
lake build
lake env lean Audit.lean
```

The [clean build output](verification/build.txt) shows the project modules compiled from source. The [audit output](verification/audit.txt) records the matrix conventions, type checks and the transitive axioms. All 22 declarations reported exactly `propext`, `Classical.choice` and `Quot.sound`. The basic Lean checks require no Python packages.

## Replay the proof export

For the additional audit, run the following with Python 3.10 or later and a Lean distribution that includes the six named tools. On systems where the interpreter is named `python3`, use that name in place of `python`.

```sh
lake env python verify.py --kernels
```

[The release script](https://github.com/wingsyuyi-satori/lyndon-ullman/blob/v1.0.0/verify.py) screens the Lean sources for proof placeholders, asks Lake to build, then runs `lean -t 0 Audit.lean` and checks the axiom sets. With `--kernels` it also invokes `leanexport` on the following eight declarations, together with their transitive dependencies.

```text
LU.kim_koberda
LU.lyndon_ullman
LU.lyndon_ullman_explicit
LU.lyndon_ullman_kernel
LU.lyndon_ullman_matrices
LU.lyndon_ullman_not_free
LU.lyndon_ullman_real
LU.lyndon_ullman_relation
```

Each run creates a new directory under `.lake/verification/`. The script checks that all eight exported names occur as theorems and that the only axiom records are the three listed above. It checks the SHA-256 digest before and after each replay and checks the declaration counts when a tool reports them. The commands run directly on the local machine. They do not use the Linux sandbox of `lake check`. Read the source before executing tools locally.

| Checker | Result on the recorded export |
| --- | --- |
| `leanchecker` | Accepted, exit 0 |
| `leanchecker-paranoid` | Accepted, exit 0 |
| `lean4lean` | 15,439 declarations, exit 0 |
| `nanoda_bin` | Exit 0 with a strict allowlist of the three standard axioms |
| `con-ron` | 15,442 declarations, verified mode, exit 0 |
| `con-leche` | 15,442 declarations, verified mode, exit 0 |

The export has 10,553 theorem records, 4,380 definitions, 489 inductive records, 13 opaque records, four primitive quotient records and three axiom records. The total is 15,442. The `lean4lean` count treats the four quotient records as a single declaration. The six commands are checks of the same proof export, with overlapping trust assumptions.

The [recorded replay](verification/replay.txt) used a Lean export in format 3.1.0, with 83,230,540 bytes and SHA-256 `c7393f5a3481a01ffa6f2de74fe23b9604eabb9af153f31f671873fc99f87fa7`. The digest identifies the file from this run. Serialization and timings may vary across environments.

## Proof map

| Paper | Formalization |
| --- | --- |
| Real boxes | [`boxes`](LyndonUllman/Boxes.lean#L186) |
| Integral and initial tables | [`integer_table`](LyndonUllman/Integral.lean#L238), [`orbit_seed`](LyndonUllman/Orbit.lean#L192), [`initial_table`](LyndonUllman/Initial.lean#L173) |
| Pair counts and multiplicities | [`select_many`](LyndonUllman/Select.lean#L19), [`quot_fiber_card`](LyndonUllman/Decode.lean#L82) |
| Prefix cancellation and amplification | [`quot_den`](LyndonUllman/Step.lean#L34), [`table_step`](LyndonUllman/Step.lean#L62) |
| Iteration and the integer grid | [`numeric_impossible`](LyndonUllman/Numeric.lean#L94), [`grid_cap`](LyndonUllman/Grid.lean#L46), [`table_cap`](LyndonUllman/Theorem.lean#L25) |
| Arbitrary sign and abstract freeness | [`rational_transfer`](LyndonUllman/Rational.lean#L36), [`hopfian`](LyndonUllman/Abstract.lean#L109) |

The paper uses logarithms to explain an integer comparison. The formal proof uses inequalities of natural numbers directly. The prose is an exposition of the mathematics and is not itself an input to Lean.

## Rebuild the paper

The [typesetting source](paper/main.tex) compiles with pdfLaTeX. The [build script](paper/build.py) adds the running heads and page numbers. To recreate the print version, run `python paper/build.py` with TeX Live, ReportLab and pypdf available. The release used TeX Live 2025, ReportLab 4.4.9 and pypdf 6.10.0. These are separate from the Lean dependencies.
