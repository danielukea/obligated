# Obligated discovery and research agenda

Created: November 15, 2026  
Updated: November 16, 2026  
Status: Discovery; requirements and research agenda, not an implementation specification  
Primary audience: A technical product owner and the people or agents developing Obligated

Next stage: [The first usable slice](DESIGN.md) proposes a bounded design using this discovery. Its design choices are recommendations, not changes to the confirmed requirements or evidence that the research questions have been settled.

Obligated is a proposed declarative system definition language, informed by Impatient Programming's Contract model and independent of an application language or framework. It describes the agreed commitments of a system and its parts, backed by runnable checks in the project's chosen stack. Its intended human review surface is the definition and its evidence: an owner should be able to validate an AI-built application without opening its implementation code. A project should also be able to regenerate its application, executable contract checks, coverage machinery and reporting from explicitly retained material.

The distinctive problem is that the enforcement system is disposable too. The first obligations must therefore describe how generated enforcement establishes credible evidence, exposes gaps and earns trust. An application, its checker and its report could otherwise agree on the same mistake.

This discovery records what is agreed, what existing approaches document, candidate obligations and the investigations needed before choosing a design. No prototype, implementation language, runner, contract syntax, schema, command-line interface or distribution format has been selected.

## 1. Problem and intended outcome

### 1.1 The human review problem

The owner needs to answer two practical questions: "Does this contract describe the application I want?" and "What evidence establishes that this version meets it?" The review must expose important assumptions, failures and omissions without requiring the owner to reconstruct behavior from code.

Code may still be inspected by automated tools and agents. The goal concerns what a human must inspect to accept the application. Whether eliminating required human code review is achievable for a particular application remains something to demonstrate, not an established property of this proposal.

The review surface must be precise enough to challenge. A promise such as "saving works" leaves durability, invalid input, concurrent updates and failure behavior ambiguous. "After a successful save, the record remains available after an application restart" provides an observable expectation, but still needs a definition of success and the assumed storage environment.

### 1.2 Five distinct assurance questions

| Question | What useful evidence would address it? | What that evidence does not establish |
| --- | --- | --- |
| Does the contract capture the owner's intent? | Human agreement, examples, rationale, explicit exclusions and resolved ambiguities. | That every necessary requirement has been discovered. |
| Do the checks enforce the contract's meaning? | Meaningful observations, known conforming and violating cases, and assessment of the generated checks. | That the application passes them or that the check designer understood every implication. |
| Does this application satisfy those checks? | Results from evaluating the identified runnable application under stated conditions. | Correctness outside the checked conditions. |
| What remains uncovered? | An application inventory, mappings to obligations, visible gaps and fault-detection results. | Completeness of the inventory itself. |
| Can everything disposable be regenerated? | A fresh generation using only a declared retained bundle, followed by evaluation. | That the next generation will succeed, or that external systems and live data can be recreated. |

A green result must have an explicit meaning across these questions. One percentage cannot answer all five.

### 1.3 Regeneration is different from rebuilding

Reproducible Builds defines reproduction around obtaining identical specified artifacts from the same source, environment and instructions. Obligated's question is different: can newly generated source preserve the agreed behavior when both application code and enforcement code are recreated? Identical source files or binaries are not currently a requirement. [Reproducible Builds definition](https://reproducible-builds.org/docs/definition/)

### 1.4 Discovery readiness and unresolved feasibility

The problem space is broad enough to support a bounded investigation. A complete system specification still depends on evidence that generated checks preserve agreed meaning, regenerated enforcement has a credible acceptance basis, nested contracts compose coherently, and owners can make sound decisions from the review surface.

The discovery is more developed on enforcement and regeneration than on the meaning and adequacy of software contracts. Responsibilities at boundaries, permitted effects, replacement compatibility, undesirable but conforming behavior, different kinds of promises, and the distinction between evaluation and operational protection need worked investigations. Their inclusion below does not establish exhaustive coverage of the software-contract problem.

These are the current priorities. Document structure, YAML composition and rendering should help test them. Naming syntax, packaging and a complete schema can remain open during that work. The immediate next activity is to resolve a bounded selection of the worked example's open choices with the owner, followed by focused generation and review experiments.

## 2. Confirmed requirements and deliberately open decisions

### 2.1 Confirmed requirements

These requirements come from the discovery conversation and the accepted document plan.

| ID | Requirement | Consequence for discovery |
| --- | --- | --- |
| R1 | Human validation centers on the contract and evidence. | Design for a technical product owner who should not need to read implementation code. |
| R2 | The system definition is language and framework agnostic. | Describe required behavior without making one ecosystem's tools universal. |
| R3 | Projects may use their stack's normal tools for enforcement. | Native test runners, analysis tools and mutation engines are permitted. A universal runtime is not implied. |
| R4 | Regeneration recreates the application and all contract machinery without old implementation code. | Include executable checks, coverage collection and reporting in what can be discarded. |
| R5 | The initial regeneration target is a fresh build in a chosen stack. | Changing an existing project to a different stack is not a required first demonstration. Testing portability in several stacks remains valuable. |
| R6 | The first obligations govern enforcement itself. | Investigate observable acceptance criteria for the machinery that produces contract results. |
| R7 | Coverage has separate views. | Account for obligations with evidence, discovered application areas without obligations, and checks' ability to detect deliberate faults. |
| R8 | Humans accept substantive changes to an agreed contract. | Agents may propose changes; regeneration cannot silently weaken the agreement. |
| R9 | Obligated covers the contract lifecycle. | Address bootstrap, agreement, enforcement on changes, coverage, contract evolution and regeneration. |
| R10 | This stage produces requirements and a research agenda. | Develop alternatives and experiments without presenting a provisional architecture as an accepted specification. |
| R11 | Support contracts for systems, subsystems and modules that compose into a comprehensive system contract. | Investigate nested scopes and obligation namespaces without assuming that contract boundaries must mirror source-code organization. |

### 2.2 Decisions deliberately left open

| Topic | Current decision |
| --- | --- |
| Retained examples and fixtures | Investigate whether requirements and decisions alone are sufficient, or portable expectations should survive too. |
| Subjective obligations | Investigate useful enforcement and evidence before choosing how human judgment participates. |
| Distribution | Compare a definition with agent instructions, an installable tool and a combination. |
| Running examples | Develop both regeneration of Obligated's machinery across languages and a small stateful web app as candidate experiments. |
| Syntax and execution protocol | No universal contract syntax, runner, schema or command-line interface is selected. |
| Specific languages and frameworks | No choices are made at this stage. |
| External verification | Normal stack tools are allowed. A required external verifier or permanently preserved executable checker has not been agreed. |
| Design preservation | Investigate which product choices, interfaces, architectural constraints and reasons must survive regeneration, and which implementation choices may be revisited. |
| Document formats and composition | Compare Markdown, YAML, JSON and HTML by role. YAML is a strong candidate for readable, machine-processable and composable contracts; no format has been selected. |
| Contract hierarchy | The intended composition includes systems, subsystems and modules with their own contracts. Namespace syntax, scope relationships and correspondence to implementation modules remain open. |
| Acceptance basis | Decide whether human agreement covers promised outcomes alone or also the interpretation and evidence criteria used to evaluate each promise. |
| Meaningful exercise and maintenance | Investigate required situations, fault assumptions, replay evidence and repeated challenges to enforcement. Antithesis supplies research patterns; no platform, universal replay mechanism or testing budget is selected. |
| Declarative language meaning | The owner clarified the concept as a declarative system definition language backed by runnable checks in any language. Investigate the shared meaning, native checking methods and capability limits; YAML remains a candidate encoding. |
| Responsibilities and unspecified behavior | Investigate what callers, components and environments owe each other, and how to distinguish required, forbidden, permitted and unresolved behavior. No default for unmentioned effects is selected. |
| Replacement compatibility | Investigate which observable properties a regenerated component must preserve for existing consumers. Neither identical behavior in every detail nor permission for arbitrary new behavior is assumed. |
| Contract adequacy | Investigate how to challenge an agreement that is faithfully implemented but fails the owner's intended use. New expectations require explicit agreement before becoming conformance criteria. |
| Kinds of promises | Explore concurrent, temporal, statistical, privacy and human-assessed claims. A common representation does not imply one evaluation method or support for every claim. |
| Operational protection | Clarify whether Obligated only produces conformance evidence or also specifies gates, runtime safeguards or monitoring responsibilities. No deployment mechanism or automatic response policy is selected. |

### 2.3 Working boundaries to test

The following are discovery assumptions, not additional confirmed requirements:

- Start with a newly bootstrapped project. Adoption by existing applications may reveal different requirements and deserves a separate investigation.
- Evaluate missing requirements, misunderstandings, weak checks and accidental bypasses first. Deliberate evasion by an agent or compromised toolchain would require a separately defined threat model.
- Treat secrets, live user data and access to external services as provisioned dependencies, not information that can be recreated from requirements. Exact recovery and migration responsibilities remain open.
- An enforcement result describes evidence under declared conditions. Any stronger claim about all possible behavior needs a corresponding argument and method.
- Generic project planning, coding practices and release automation remain project-specific. Obligated's responsibility is the contract lifecycle and its evidence.

## 3. Working vocabulary and conceptual boundaries

These terms describe responsibilities; they do not prescribe file layouts or data schemas.

| Term | Working meaning |
| --- | --- |
| System definition language | The vocabulary and composition rules used to express system agreements; its shared meanings and supported claims remain under investigation. |
| System definition | A description of a particular system's agreed responsibilities and constraints. This may describe an application or the contract machinery itself. |
| Bootstrap definition | The reusable, portable description of what generated contract machinery must do, distinguished here from an individual application's definition. |
| Bootstrap obligation | A candidate obligation governing generated enforcement, coverage, reporting or regeneration. |
| Project contract | The project's agreed functional and nonfunctional promises, with enough context to interpret them. |
| Obligation | A specific promise whose meaning and acceptance basis can be examined. |
| Enforcement machinery | The generated checks, adapters, runner integration, inventory and coverage collection, and result reporting. |
| Conformance evaluation | Assessment of an identified implementation against an agreement, producing evidence and its limitations. Detection does not itself prevent a violation. |
| Operational safeguard | A mechanism intended to prevent, contain or respond to behavior during operation. Its inclusion in Obligated's responsibilities is open. |
| Evidence | Observations or arguments supporting a particular obligation for identified artifacts and conditions. A check's existence is not evidence that it executed successfully. |
| Application inventory | A discovered account of relevant surfaces, behavior areas and effects, with its method and boundaries. |
| Retained bundle | The explicitly preserved information available to a regeneration. Its contents are an open design question. |
| Regeneration drill | A controlled exercise that recreates disposable artifacts from the retained bundle and evaluates the result. |
| Challenge | A controlled conforming or violating case used to evaluate application behavior or enforcement quality. |
| Meaning preservation | Whether generated checks enforce the interpretation the owner agreed, including its scope and conditions. |
| Acceptance basis | The trusted inputs, tools, observations and human decisions used to justify accepting a generated enforcement system and its results. |
| Exercise evidence | Evidence that a relevant condition or sequence actually occurred during evaluation; distinct from a check being declared or its condition holding when encountered. |
| Fault model | The failures, timing variations and environmental conditions within which an obligation is assessed, including any required recovery conditions. |

Conceptually, the reusable bootstrap definition constrains a project contract and its generated enforcement. The project contract constrains the application. Evidence must connect those responsibilities to actual observations. This distinction clarifies the two uses of "system definition" without prescribing different languages, tools or file trees.

The existing term "enforcement machinery" primarily refers to conformance evaluation in this discovery. A failed check does not imply that deployment was blocked, an operation was prevented or an incident was contained. When such protection is promised, its behavior and evidence need separate treatment; Q16 explores whether Obligated should require or merely accommodate it.

The minimum interfaces to investigate are therefore behavioral: receiving an agreed contract and project constraints; exposing obligation accounting and execution results; publishing coverage and limitations; and describing sufficient regeneration inputs. Their encoding and invocation remain unchosen.

### 3.1 Composition by system responsibility

The owner clarified that composition primarily means systems, subsystems and modules having their own contracts, brought together into a comprehensive system contract. Reusable capability templates and dividing documents across files remain possible supporting mechanisms, but neither alone captures this intended model.

A candidate model gives each contract its own obligations and references to child contracts. Namespaces identify obligations across the composed system, while explicit relationships describe dependencies and interactions that cross the ownership hierarchy. These responsibilities can be represented in YAML; no physical document layout or namespace syntax is selected.

The hierarchy should support examining a module locally and understanding its contribution to the whole. An obligation's owning contract and its applicable scope may differ: a system-wide promise can affect several modules without needing independently maintained copies of that promise in each one.

Whether the hierarchy represents stable logical responsibilities or prescribes the generated application's actual module structure is an open design question. The former permits implementation organization to change; the latter preserves more architectural design. Some projects may intentionally bind selected boundaries while leaving others flexible.

### 3.2 Working characterization as a declarative language

The owner's clarification makes the central object a system definition language, rather than only a convention for writing documents. A candidate description is a declarative, compositional system specification language with defined meanings for its promises and evidence. YAML could encode those definitions; native tools could realize their checks; rendered views could help people assess the same agreement.

Discover what meaning must remain stable across those realizations. Different stacks may use different observation mechanisms without being free to reinterpret the promise. Investigate how unsupported concepts remain visible, how native extensions describe their scope, and how application generation remains distinct from checking the result. This characterization selects neither a formal logic nor a universal interpreter, compiler or testing backend.

"Any language" has three separate ambitions: applications may use different implementation languages; checks may use project-native tools; and equivalent definitions retain their meaning across those realizations. The first two do not establish the third. Whether acknowledgment, restart, ownership and data equality mean the same thing is part of the language problem.

Investigate a small semantic core covering scope and identity, observable actions and facts, state and effects, time and quantification, environmental assumptions, composition, and the authority of evidence. This is a conceptual inventory, not a mandatory schema. Candidate execution approaches include a shared evaluator with native observation adapters, generated native checks, or a mixture with explicit project-specific methods and capability limits.

## 4. Existing approaches and relevant evidence

The following observations describe primary-source documentation reviewed for this discovery. They are not independent execution audits or a claim to have surveyed every existing tool.

### 4.1 Specification workflows

| Approach | Documented capability | Useful pattern and boundary |
| --- | --- | --- |
| OpenSpec | Maintains specifications and change artifacts. Its CLI describes validation as structural checks; an optional verification skill checks implementation against the plan. | Borrow the accessible specification and change model. Distinguish structural validation and agent assessment from behavioral execution evidence. [CLI reference](https://openspec.dev/docs/cli), [skills reference](https://openspec.dev/docs/skills#openspec-verify-change). |
| GitHub Spec Kit | Separates project principles, requirements, planning and implementation. It includes clarification, consistency analysis and convergence assessment against project artifacts. | Borrow explicit ambiguity resolution and separation of requirements from technical choices. Convergence assessment does not by itself establish the proposed assurance about regenerated enforcement. [Agentic SDD reference](https://github.github.io/spec-kit/reference/agentic-sdd.html). |

### 4.2 IMP contracts and regeneration

IMP's rules link functional and nonfunctional obligations, executable contracts, regeneration, mutation testing and published coverage. Its FAQ treats eliminating human code review as a long-term goal and still calls for it according to blast radius. Obligated adopts a stronger intended human review outcome; that outcome must be evaluated. [IMP rules](https://impatientprogramming.org/rules/), [IMP FAQ](https://impatientprogramming.org/faq/)

The public Agora case study reports component regeneration from written intent, decisions and executable contract tests. This is relevant evidence for contract-driven regeneration, but retaining those tests preserves an executable oracle. Recreating that oracle and its reporting machinery introduces another problem. The public account is author-reported evidence, not a replication performed here. [Agora case study](https://impatientprogramming.org/case-studies/born-at-zar/)

IMP also preserves design knowledge. Rule 14 retains the artifact used to discuss design and architecture as a design record. Rule 17 separates occasional regeneration drills from regeneration justified by a better design. These rules do not require reopening every design decision whenever implementation is recreated. [IMP design rules](https://impatientprogramming.org/rules/)

The hosted contributor essays disagree about what regeneration can safely discard. Muhannad Salkini proposes retaining a scoped account of rejected approaches and their reasons. Stephen Margheim argues against routine regeneration because working code holds decisions and patterns that specifications may omit. These are practitioner arguments, not comparative demonstrations or additional canonical IMP rules. Salkini's claim that certain operational failures cannot be tested is stronger than the examples establish: freshness, latency or deployment safety may become executable obligations when their conditions are specified. The shared concern worth investigating is loss of learned reasons. [Salkini's extension](https://impatientprogramming.org/essays/muhannad-salkini-rule-17-what-the-contract-can-t-hold/), [Margheim's pushback](https://impatientprogramming.org/essays/stephen-margheim-code-is-cheap-now/)

| Approach | Documented capability | Useful pattern and boundary |
| --- | --- | --- |
| Covenant | An Elixir contract layer with numbered obligations, test bindings, coverage, decision records, mutation testing and regeneration packs. Packs preserve executable contract tests and public-surface stubs while excluding the application implementation. | The closest reviewed contract infrastructure. Its obligation accounting and regeneration context are useful precedents; preserving executable tests differs from R4. [Covenant README](https://github.com/tools4imps/covenant). |
| flinch | A Go mutation gate for code declared covered by a contract. Mutants must be killed or explicitly declared; its score is informational. | Useful obligation-to-fault accounting, including uncovered and ineffective checks. Mutation of a declared scope does not establish completeness of that scope. [Build failures](https://github.com/tools4imps/flinch#what-fails-the-build), [survivor declarations](https://github.com/tools4imps/flinch#declaring-survivors). |

Covenant's coverage denominator is active written obligations, excluding retired obligations and declared exceptions; it counts obligations with passing tagged test evidence. This measures something useful but cannot establish that every relevant behavior has an obligation. [Covenant coverage](https://github.com/tools4imps/covenant#use)

Covenant's convention also captures public surfaces, environment facts, side-effect ordering, known limits and questions from prior regenerations. These suggest useful context categories to investigate without adopting its layout or Elixir-specific machinery. [Contract convention](https://github.com/tools4imps/covenant/blob/main/docs/contract-convention.md)

### 4.3 Portable expectations and executable examples

| Approach | Documented capability | Useful pattern and boundary |
| --- | --- | --- |
| Cucumber and Gherkin | Human-readable scenario steps connect to executable step definitions. Free-form descriptions are ignored during execution. | Portable descriptions can have native execution adapters. A readable promise alone does not establish that generated glue enforces it. [Gherkin reference](https://cucumber.io/docs/gherkin/reference/). |
| Pact | Consumer tests create interaction contracts; provider verification evaluates the expected interactions against the provider. | An explicit artifact separates expectations from verification. Its focus is service interactions rather than all application semantics. [How Pact works](https://docs.pact.io/getting_started/how_pact_works). |
| JSON Schema Test Suite | Supplies language-independent test data for implementations, leaving conversion into native tests to implementers. | A precedent for retaining expectations without retaining stack-specific executable tests. [Test suite](https://github.com/json-schema-org/JSON-Schema-Test-Suite). |
| Bowtie | Uses small implementation-specific harnesses and a common input/output protocol to collect and compare JSON Schema results. | A precedent for independently challenging different implementations. It does not imply that Obligated needs a universal protocol or containers. [Implementation guide](https://docs.bowtie.report/en/latest/implementers/). |

### 4.4 Techniques that strengthen evidence

Mutation testing supplies evidence about sensitivity to particular faults. Stryker distinguishes surviving, uncovered, invalid, ignored and timed-out mutants, with different effects on its metrics. Obligated must investigate how to preserve these distinctions when combining native tools; an underlying tool's detection score cannot automatically become proof of a particular obligation. [Stryker mutant states and metrics](https://stryker-mutator.io/docs/mutation-testing-elements/mutant-states-and-metrics/)

Stateful testing can generate action sequences and compare behavior with a model, addressing promises that span multiple operations. Such a model is another expression of expected behavior whose correctness must be examined. It is a candidate method, not a requirement for every project. [Hypothesis stateful testing](https://hypothesis.readthedocs.io/en/latest/stateful.html)

Formal verification does not remove specification adequacy as a problem. Dafny's analysis gives examples where contradictory assumptions allow false claims to be proved and where a specification leaves return values unconstrained. This supports investigating reachable scenarios, meaningful counterexamples and the strength of promises independently of a successful verification result. [Dafny specification analysis](https://dafny.org/blog/2023/10/27/proof-dependencies/)

SLSA verification summaries bind a result to an artifact, policy and verifier. They also explicitly retain trust in the verifier. This is a useful analogy for evidence identity and freshness, not a proposal to adopt SLSA or signatures as Obligated's reporting format. [SLSA verification summary](https://slsa.dev/spec/v1.2/verification_summary)

### 4.5 Precise meaning and component composition

NASA's Formal Requirements Elicitation Tool (FRET) accepts hierarchical requirements in structured natural language and assigns them precise semantics. It supports explanations through natural language, logic, diagrams and interactive simulation, and exports requirements to analysis tools. This is a useful precedent for investigating how a readable contract and its visual views can share a defined meaning. It does not demonstrate the proposed regeneration of an entire application's enforcement machinery. [NASA FRET overview](https://software.nasa.gov/software/ARC-18066-1)

The Assume Guarantee Reasoning Environment (AGREE) is a compositional model checker for AADL models. It reasons about architectural layers using component assumptions about their environments and guarantees about their behavior. Its model provides a research lead for obligations that span contract scopes, including whether a dependency supplies what its consumer assumes. Its formal modeling environment is not a selected dependency for Obligated. [AGREE overview](https://loonwerks.com/tools/agree.html)

The next research questions are specific: how FRET helps a human notice a wrong interpretation; which composition conditions AGREE establishes beyond independent local success; and which of those ideas remain useful when obligations are evaluated through ordinary project tools. Study their semantics and failure examples before considering their implementation mechanisms.

### 4.6 Antithesis and maintaining correctness

Antithesis's writing supplies a complementary philosophy: make required properties explicit, explore behavior continuously, and challenge the adequacy of the testing system. The following are documented arguments and author-reported experiences, not independent evaluations of its platform.

| Article | Finding relevant to Obligated |
| --- | --- |
| [A declarative restoration](https://antithesis.com/blog/2026/declarative_testing/) — Serdar Benderli, March 18, 2026 | Proposes continuous correctness through human-readable, machine-checkable properties, automated exploration, deterministic replay and hostile testing conditions across development. This is a proposed practice, not evidence that readable prose executes without an interpretation mechanism. |
| [Why Antithesis?](https://antithesis.com/blog/2026/hillel-joins-antithesis/) — Hillel Wayne, October 30, 2026 | Different verification methods have complementary tradeoffs. An abstract model may cover all modeled executions while omitting a crucial implementation detail; simulation exercises actual code across a subset of executions. Preserve the distinction between model evidence and implementation evidence. |
| [The pragmatic magic of semi-formal methods](https://antithesis.com/blog/2025/semi_formal_proofs/) — Vidhi Katkoria and Justin Moore, May 12, 2025 | Makes entities, assumptions, requirements and implementation obligations explicit, using types and reviewed reasoning for enforcement. This supports several kinds of evidence, not only runtime tests. Its implementation-associated review remains part of the approach. |
| [Why we taught agents to break distributed safety properties](https://antithesis.com/blog/2026/mutation-testing/) — Rohan Padhye, September 25, 2026 | Challenges generated checkers with realistic violations of distributed-system properties. Separates failures to exercise faulty behavior from failures to notice it. The reported campaign includes properties it could not falsify; successful mutation checks do not establish complete specifications. |
| [Our own worst best customer](https://antithesis.com/blog/2025/testing_pangolin/) — Harrison Brown, March 27, 2025 | Describes using reachability checks and amplified rare conditions to assess whether a supposed fix was tested meaningfully. Also reports mistaken assertions, false positives, slow feedback and performance-testing limitations. A quiet run after a fix can be weak evidence. |
| [An ounce of prevention is worth a pound of cure](https://antithesis.com/blog/preventing_bugs/) — Youhana Naseim, June 18, 2024 | Argues for reducing defects before deployment rather than concentrating investment on managing their consequences. Early detection and reproducibility are presented as ways to make continued change safer and reduce recurring operational work. |

Antithesis's assertion documentation separately represents a condition that must hold on encounters, a required encounter, and a situation that must occur at least once. An existential witness does not establish that every operation eventually completes, and repeated passing observations do not prove a universal invariant. These distinctions are useful candidates for contract semantics without adopting its SDK categories verbatim. [Asserting correctness](https://antithesis.com/docs/product/writing_tests/assertions/)

Its assertion catalog records declared assertions separately from execution encounters, providing a precedent for exposing checks that never ran. Its testing guidance also recommends known-bug challenges and tracking reliable, timely rediscovery. These patterns strengthen the question of whether enforcement still works as the system changes. [Assertion catalog](https://antithesis.com/docs/reference/sdk/assertion_cataloging/), [Is Antithesis working?](https://antithesis.com/docs/best_practices/is_antithesis_working/)

**Implication for discovery:** Preserve agreed meanings while repeatedly assessing the implementation, the exploration that reaches important situations and the checkers that interpret outcomes. Investigate those responsibilities separately. The reviewed material does not show that an agent can faithfully regenerate its oracle from prose or certify the oracle's completeness. Antithesis remains a research source, not a required service, runtime or toolchain.

### 4.7 Declarative language precedents

The delegated concept research identifies three additional bounded precedents, alongside FRET, AGREE and Cucumber already discussed:

| Precedent | Documented idea and its boundary |
| --- | --- |
| [TLA+](https://lamport.azurewebsites.net/tla/high-level-view.html) | Specifies behavior over time rather than only valid data snapshots. A model describes an abstraction, so model-level evidence must not silently stand in for implementation conformance. |
| [CUE unification](https://cuelang.org/docs/tour/basics/unification/) | Combines data constraints only when their values do not conflict. This suggests investigating composition that exposes incompatible promises rather than silently replacing one with another; data-constraint consistency is narrower than whole-system correctness. |
| [OpenAPI](https://spec.openapis.org/oas/v3.2.1.html) | A bounded, language-independent HTTP interface vocabulary supports multiple tools and extension fields. This provides an ecosystem precedent, not semantics for all application behavior. An extension's presence alone cannot establish that a checking method supports it. |

AGREE makes a particularly important boundary explicit: lowest-level contracts are assumed true in its compositional reasoning and need separate implementation verification. Its export mechanisms also have capability limits. A coherent hierarchy of promises and a conforming implementation are distinct results. [AGREE verification guide](https://github.com/loonwerks/AGREE/blob/master/com.rockwellcollins.atc.agree.doc/src/user-guide/04.03-Main-Features.markdown)

**Inference for Obligated:** The definition should describe acceptable behavior under stated conditions, with implementation freedom where the agreement leaves choices open. Generation consumes that definition; it does not supply the definition's meaning merely by producing code. Native checking methods must expose what they interpret and what remains unsupported. The next useful comparison is two realizations of one small agreed meaning, rather than a comprehensive new language syntax.

### 4.8 Contract responsibilities, effects and adequacy

The following foundational sources address gaps that a testing-tool comparison alone does not resolve. Their implications for Obligated are research proposals, not adopted semantics.

| Primary source | Documented idea | Investigation for Obligated |
| --- | --- | --- |
| [Eiffel's Design by Contract introduction](https://www.eiffel.com/values/design-by-contract/introduction/) | Describes mutual obligations: a caller establishes a routine's preconditions and the supplier provides its postconditions. | Distinguish a component's valid-input assumptions from a public system's responsibility to handle invalid input. Identify who establishes each assumption. |
| [OpenJML frame conditions](https://www.openjml.org/tutorial/FrameConditions) | Specifies which memory locations a method may assign; a postcondition about one value does not by itself preserve unrelated state. | Explore permitted and forbidden application effects, including unchanged records and external communication. Extending this idea beyond memory is an analogy, not an existing whole-system capability of these clauses. |
| [Liskov and Wing, A Behavioral Notion of Subtyping](https://www.cs.cmu.edu/~wing/publications/LiskovWing94.pdf) | Defines behavioral substitution around preserving properties available from a type's specification, including invariants and history constraints; the paper does not address liveness. | Investigate replacement compatibility for generated components and their consumers. This is a foundation for inquiry, not a complete theory of application regeneration or progress guarantees. |
| [NASA requirements validation guidance](https://swehb.nasa.gov/spaces/SWEHBVD/pages/102695440/SWE-055%2B-%2BRequirements%2BValidation) | Treats validation against intended use, stakeholder expectations and the operating environment as a lifecycle activity. | Challenge whether the agreement describes the desired product, separately from whether generated checks faithfully enforce it. |

These sources motivate Q11–Q14 and the E0 extensions. They do not require adopting Eiffel, JML, an object-oriented hierarchy or NASA's development process.

### 4.9 Synthesis

The promising contribution is a portable declarative system agreement that also defines obligations for its own generated enforcement, plus a way to assess the application and that enforcement after regeneration. The reviewed tools provide useful parts of this combination. Their documented capabilities do not establish the whole proposed outcome.

The hard question is not whether an agent can create tests. It is what an owner can reasonably conclude from those tests, their execution and the coverage report when the agent can regenerate all three.

There is an important difference between an ineffective assertion and a faithful check of the wrong interpretation. Mutation testing may expose the former while the application and checker share the latter. Evaluation must challenge both failure modes.

A third failure concerns the agreement itself: an implementation may satisfy the agreed interpretation and still be unsuitable for the intended use. Discovering that gap calls for contract validation and an explicit revision, rather than retroactively calling a faithful checker incorrect. The expanded example separates these three cases.

## 5. Candidate bootstrap obligations

The following are proposed requirements for investigation, not an agreed normative contract. B1–B10 are discovery references, not a selected identifier syntax. Acceptance criteria describe observable outcomes and leave native tooling choices open.

### B1. Complete obligation accounting

**Purpose:** Prevent obligations from disappearing between agreement, execution and reporting.

**Observable acceptance criteria:** The result accounts for every active obligation in the identified contract. Required evidence that failed, was absent, was skipped or could not be evaluated is visible. Unknown references and duplicate or omitted accounting are surfaced. A passing check cannot cancel another required check's failure for the same obligation.

For runtime evaluation, the declared checks and required scenarios are accounted for independently of recorded encounters. A collector cannot infer the entire expected inventory from events that happened to arrive.

**Counterexample:** Ten obligations exist, but only nine have discovered checks. The report displays nine passes and announces that the contract is met.

### B2. No empty or broken success

**Purpose:** Prevent absence of evaluation from being confused with successful evaluation.

**Observable acceptance criteria:** Zero discovered checks, a missing adapter, unavailable required dependency, incomplete execution, or unreadable results cannot produce an overall successful verdict. An intentionally inapplicable obligation must have a visible, agreed basis; it cannot disappear as a silent skip. Distinguish an evaluated violation from inability to evaluate.

**Counterexample:** The runner starts in the wrong directory, discovers no tests and exits successfully; reporting converts that exit status into "all obligations met."

### B3. Faithful interpretation and relevant observations

**Purpose:** Connect the agreed meaning of a promise to meaningful observations of the actual application or declared component boundary.

**Observable acceptance criteria:** Evidence identifies the interpretation evaluated, relevant conditions, boundary exercised and outcome observed. Checks distinguish conforming and violating cases that separate plausible interpretations of the promise. Obligation tags or matching wording alone cannot establish this connection. Test doubles have a stated role; component evidence cannot silently stand in for evidence about production wiring or an entire deployed workflow.

**Counterexample:** The contract permits only a record's owner to read its contents, but the application and correctly tagged checks both permit any signed-in user. Every check passes against the wrong interpretation. A second example is a persistence check that observes a mock save call while claiming restart durability.

### B4. Meaningful detection and attribution of violations

**Purpose:** Establish that checks reject incorrect behavior for the right reason.

**Observable acceptance criteria:** A known conforming case is accepted and a known violation is rejected through the normal evaluation path. Evidence identifies the affected promise. Compilation errors, collector failures and unrelated crashes are distinguished from observation of a contracted violation. A crash or timeout can be relevant when the obligation itself concerns that behavior, but its interpretation must be explicit.

A seeded-fault result distinguishes whether the fault was introduced successfully, the relevant conditions occurred, violating behavior manifested, and the intended check detected it. Executing a mutated site without causing the promised violation does not by itself demonstrate a weak checker.

**Counterexample:** A deliberately incorrect calculation also breaks test startup. The infrastructure error is counted as evidence that the calculation's numeric requirement was enforced.

### B5. Challenges to the enforcement machinery

**Purpose:** Evaluate the generated checker and reporting path as software with its own failure modes.

**Observable acceptance criteria:** Assessment includes omission of required evidence, disabling the last effective check for a promise, an omitted result and incorrect aggregation. Missing required evidence cannot preserve an apparently valid success. Known violations challenge weakened assertions to determine whether the promise remains enforced; redundant checks may legitimately preserve enforcement. Evidence states which mechanism observed each challenge and which expectations or tools it trusted.

Assessment also includes an application and checker that share a deliberate misunderstanding of a disclosed promise. Independently fixed expectations must distinguish that pair from a conforming implementation. A successful experiment must state how a later project owner would obtain the proposed acceptance basis; the experiment's evaluator cannot silently become an unexplained production trust assumption.

Repeat meaningful challenges after changes to workloads, assumptions, adapters or regenerated enforcement. Record rediscovery frequency and detection latency under stated conditions. A missed challenge calls for investigation of the seed, exploration, interpretation or infrastructure; it cannot silently strengthen the claim of correctness.

**Counterexample:** Replacing an assertion with an unconditional pass leaves all enforcement self-tests green because those self-tests check only that the runner exits normally.

This obligation cannot solve trust by adding an endless chain of self-tests. The evaluation must state where independent expectations, ordinary tools and human agreement provide its basis.

### B6. Coverage with explicit boundaries

**Purpose:** Make each coverage view interpretable and reveal gaps in the declared evaluation scope.

**Observable acceptance criteria:** Results identify the inventory, discovery method, denominator and exclusions for each view. An added in-scope surface can appear as a gap even if no obligation or check mentions it. Unsupported discovery areas remain visible. A mapped surface is not automatically evidence that every behavior on it is specified.

**Counterexample:** The application adds an endpoint. Because inventory is copied only from the contract's own endpoint list, the coverage report stays at 100% without noticing it.

### B7. Evidence bound to evaluated artifacts

**Purpose:** Prevent valid evidence from being applied to the wrong version or execution context.

**Observable acceptance criteria:** Evidence identifies the contract, application, enforcement machinery and relevant configuration evaluated, together with the fault model, exploration budget and replay limitations where relevant. A change affecting the claim invalidates or qualifies reuse of previous evidence. The mechanism can be native to the project; no particular digest format, signing system or provenance service is selected.

**Counterexample:** A successful report from yesterday is displayed beside today's changed runnable application without indicating the mismatch.

### B8. Visible assumptions, exceptions and uncertainty

**Purpose:** Let the owner understand conditions and limitations affecting acceptance.

**Observable acceptance criteria:** Environment assumptions, waived obligations, excluded surfaces, unsupported checks, unreliable results and human assessments are distinguishable. Required evidence remains unresolved when it cannot be obtained. Any exception's authority and effect on acceptance are visible; passing results do not hide it.

**Counterexample:** A storage outage skips durability checks. The report removes them from the denominator and announces complete coverage without showing the exception.

### B9. Regeneration preserves agreement and exposes insufficiency

**Purpose:** Make clean regeneration a test of the retained material without changing the owner's promises to fit the generated result.

**Observable acceptance criteria:** The regeneration records its allowed inputs and recreates application and enforcement artifacts from them. Missing information and ambiguous promises produce visible questions or limitations. Existing agreement remains authoritative until a human accepts a substantive change. The rebuilt machinery is challenged as well as run against the rebuilt application.

**Counterexample:** A fresh generation cannot recreate restart durability, so it changes "persists after restart" into "remains visible during the current session" and reports success against the weakened wording.

### B10. Meaningful exercise of evaluation conditions

**Purpose:** Prevent unexercised runtime conditions from being treated as adequate evidence for a promise.

**Observable acceptance criteria:** Runtime evidence identifies the required situations, whether they occurred, and whether their relevant observations were evaluated. Required and intentionally optional situations are distinguishable. If a required situation never occurs, its runtime claim remains unestablished; failure to encounter it is not proof that it is impossible. Static, type-based or formal evidence states its own acceptance basis rather than fabricating runtime encounters. Required situations concern semantic behavior and need not preserve old source-code paths after regeneration.

**Counterexample:** Every write in a run succeeds. An assertion about preserving state after a failed write is never evaluated, yet the system reports the failed-write obligation fully demonstrated because no assertion failed.

### Cross-cutting requirements to investigate

Readability of the evidence, replay of failures, reasonable execution cost and compatibility with project workflows also matter. These need concrete criteria before becoming bootstrap obligations. A technically complete report that the owner cannot assess would fail the product goal even if its accounting were correct.

## 6. Coverage model to investigate

Three views are confirmed; their operational definitions remain proposals.

| View | Candidate accounting | Required interpretation |
| --- | --- | --- |
| Obligation evidence | Active obligations with sufficient current evidence, including whether required situations and observations were exercised; show failed, missing, unresolved and excepted obligations. | Defines evidence sufficiency for the chosen method. Declaring a runtime check, reaching it and observing it pass are distinct facts. |
| Application areas without obligations | Discovered in-scope inventory items lacking an obligation mapping, with exclusions and discovery limits shown. | Measures gaps relative to the discovered inventory, not every possible behavior of the application. |
| Fault sensitivity | Outcomes for deliberate faults and challenges, distinguishing successful injection, exercise, manifested violation and meaningful detection; track repeated challenges under stated budgets. | An untriggered seed, an invalid mutation and an exercised violation missed by its checker have different meanings. A score concerns selected faults, not universal correctness. |

The inventory may include public interfaces, user journeys, state transitions, persisted formats, background work, events, external effects and operational constraints. These are candidate categories, not a mandatory universal checklist. Source analysis, runtime observation and declared scope can contribute different information.

Discovery must examine how to reconcile inventory sources. If a runtime trace does not exercise an endpoint found in source, the discrepancy matters. If a source scanner cannot inspect dynamic registrations, its limitation matters. A report assembled only from the obligations it already knows cannot independently discover missing obligations.

A worked interpretation could be: "10 active obligations; 8 have sufficient evidence, 1 failed and 1 is unresolved. Of 12 discovered interface surfaces, 2 have no obligation mapping. Of 20 valid deliberate faults, 17 were detected and 3 survived; 2 additional challenges could not run." These counts answer different questions and should remain separate. They still do not establish that the other ten surfaces have comprehensive promises.

Ordinary line or branch coverage may help locate execution gaps, but execution of code is not the same as specifying its behavior. Native mutation scores may help assess checks, but their definitions must be preserved when interpreting them at the obligation level.

The expanded contract questions refine these same views. Inventory can expose an extra effect without deciding whether it is forbidden; the agreement must supply that meaning. Obligation evidence must retain the population and observation boundary for quantitative or absence claims. A counterexample to the owner's intended use can reveal a missing promise even when all written obligations have evidence. None of these findings creates a denominator for all possible requirements.

### 6.1 Coverage of meaningful situations

Refine the three views above rather than invent a single comprehensive percentage. For runtime claims, investigate accounting for the following distinctions:

| Observation | What it can support |
| --- | --- |
| A promise and its evaluation sites are declared. | The expected evaluation inventory exists, independently of runtime events. |
| The relevant condition or sequence occurred. | The workload exercised this situation under the stated assumptions. |
| The intended observation was made and held. | No violation was observed in these evaluated encounters. |
| A known violating variant manifested and was detected. | The enforcement was sensitive to that meaningful challenge. |

For example, a failed-write promise may have a registered check but zero failed writes. A green run then supplies no runtime evidence about its failure handling. Required situations remain unestablished until adequate evidence is available. An optional or proven-impossible situation needs a different stated basis; non-encounter alone cannot establish impossibility. An input category, a call count or a line hit also need not establish that the relevant sequence occurred.

Keep safety, exercise and progress meanings separate. "No acknowledged record was lost" concerns prohibited behavior; "a restart occurred with acknowledged records present" witnesses exercise. "Every pending save eventually completes after recovery" requires more than one successful completion. Define recovery assumptions, any evaluation window and treatment of pending operations. Antithesis documents a fault-pause pattern for recovery evaluation while warning against using quiet periods to hide failures that should be tolerated during normal operation. [Recovery evaluation](https://antithesis.com/docs/product/writing_tests/controlling_faults/pause_faults/)

### 6.2 Evidence that enforcement notices violations

Use meaningful challenge outcomes to identify what needs improvement:

| Challenge outcome | Candidate interpretation |
| --- | --- |
| Injection or evaluation infrastructure failed. | No usable sensitivity result; investigate the setup. |
| Required triggering conditions were not reached. | An exercise gap; the checker's sensitivity remains unknown. |
| The seeded change ran but no violation manifested. | Reassess the seed and scenario; execution alone does not establish that the promise was broken. |
| Independent observation established the violation, but the intended checker passed. | An enforcement gap or interpretation mismatch. |
| The intended checker identified the manifested violation. | Evidence of sensitivity to that challenge under these conditions. |

Report known-violation rediscovery frequency and latency alongside the workload, fault configuration and budget. These are diagnostic measures, not a universal passing threshold. A prior detection does not excuse a later missed required challenge. Actual native mutation patches may be disposable; preserving a semantic challenge is a separate retained-input decision under Q1.

## 7. Contract lifecycle to investigate

The following workflow is a candidate realization of R9. It defines responsibilities rather than commands or a mandatory sequence of ceremonies.

| Stage | Responsibility | Evidence or outcome to examine |
| --- | --- | --- |
| Bootstrap | Interpret the portable system definition in the chosen stack and establish enforcement capabilities. | Capability gaps and results of challenges to the generated machinery. |
| Agreement | Capture intent, obligations, assumptions and important decisions; resolve substantive ambiguities with the owner. | An identifiable human-accepted baseline. |
| Enforcement on changes | Evaluate the relevant application version using generated native machinery and suitable exploration. | Current results, meaningful exercise, coverage gaps and sensitivity evidence within stated budgets. |
| Contract evolution | Discover missing promises, propose changes and preserve the meaning and authority of accepted records. | Reviewable semantic changes and clear effects on existing evidence. |
| Regeneration | Recreate disposable application and enforcement artifacts from an explicit retained bundle. | Input manifest, questions, recreated artifacts and independent evaluation results. |

A discovered defect may reveal missing wording, ineffective enforcement or an implementation violation of an already adequate promise. The workflow should investigate that distinction rather than automatically classify every defect as a new requirement.

Contract validation can also begin with a conforming but unwanted outcome. Use it to revisit intent, competing stakeholder expectations and permitted effects. If the owner strengthens the agreement, identify the new baseline and evidence needs; preserve the distinction between prior conformance and suitability under the revised intent. Compatibility review should consider affected callers as well as the changed component. Whether any result triggers a deployment gate or operational response remains the separate Q16 decision.

The discovery must also consider updates to Obligated's system definition. If a new definition changes what counts as sufficient evidence, an old green report cannot silently acquire the stronger meaning. Compatibility and migration policy remain design questions.

### 7.1 Maintaining correctness through change

The candidate maintenance loop is to preserve agreed promises while repeatedly challenging their realization:

1. Identify the obligations, dependency assumptions and evidence affected by a change, including the enforcement machinery itself.
2. Evaluate the new version within a declared fault model and budget, exposing which important situations were exercised.
3. Triage an adverse result: implementation violation, mistaken check, inadequate exploration, changed assumption or missing agreement. Do not weaken a promise merely to restore green results.
4. After a proposed fix, replay a relevant failure where possible and establish that the semantic triggering situation is still exercised. A newly quiet report is not enough if the workload stopped producing the case.
5. Rechallenge changed or regenerated enforcement with known violations, then publish fresh evidence bound to the evaluated versions and remaining limits.

Types, checked interfaces, formal arguments and runtime exploration can each contribute according to their stated scope. The system should investigate how changes invalidate their assumptions, rather than require every obligation to become another runtime test.

Replay requirements depend on the environment. Record relevant inputs, initial state, versions, configuration, scheduling or fault information and replay limitations. A random seed alone need not reproduce a whole-system failure. Replay artifacts used in independent evaluation are not automatically permitted generation inputs; each arm's manifest still governs access.

Testing frequency and cost remain project choices. Short checks during edits and longer exploration before acceptance or periodically are candidate arrangements. Expensive checks can reduce the number of situations explored, so record feedback latency and budgets when assessing evidence. This does not introduce mandatory hosted testing, deterministic hypervisors, release automation or one universal test distribution.

## 8. Open questions and investigations

### Q1. What survives regeneration?

**Alternatives:** Requirements, intent and decisions alone; those records plus portable examples and fixtures; or a richer bundle containing reference models, traces and known violations. An explicitly separate preserved-checker control can measure the additional risk and cost of recreating enforcement; it does not fulfill R4. The experimental arms and permitted inputs are distinguished in Section 9.

**Benefits and risks:** A smaller bundle tests whether prose is sufficient but leaves more interpretation to generation. Portable cases preserve concrete meaning but can overfit examples. Models express broad behavior but introduce another maintained artifact whose mistakes can be shared by the checker.

**Evidence needed:** Compare these approaches under the same disclosed promises and independent evaluation cases in experiments E1 and E2. Record missing information, interpretation differences, failures and maintenance effort. No retained format is selected here.

Include known-violation descriptions, replay histories and fault recipes in the input-accounting exercise. Such material can support evaluation without automatically becoming authoritative wording or allowed regeneration input. Native mutation patches need not survive when their semantic challenge can be recreated. Record which use each artifact serves.

### Q2. How does regenerated enforcement earn trust?

**Alternatives:** Native tools and self-tests; shared portable conformance challenges executed by native tools; independent generation or review of checks; or combinations with an external evaluator.

**Benefits and risks:** Native integration reduces adoption work but can share the generator's misunderstandings. Conformance cases make expectations concrete but finite. Independent assessment can reveal different errors but agreement between evaluators is not proof that either is correct. An external evaluator creates an additional trust and distribution boundary.

**Owner decision:** Does accepting an obligation also accept a readable account of its interpretation and what evidence would be sufficient, or is that account derived independently? The amount of formal structure and human review this requires remains open.

**Evidence needed:** For each candidate approach, identify the retained agreement, trusted expectations, tool assumptions, human assessments, failure challenges and unresolved evidence that prevents acceptance. Distinguish how the experiment evaluates a checker from how a future project owner accepts it. Corrupt the application, checks and reporter separately, then challenge a shared misunderstanding in both application and checks. Evaluate false success and rejection of valid behavior without imposing a universal external service or permanently retained executable kernel.

Investigate sensitivity over time as well as on first acceptance: can the setup reliably reach and detect the same meaningful violation after workload changes, fixes and regeneration? Agree which situations require runtime exercise, which may remain optional, and when another method provides adequate evidence instead. Passing an obligation and exercising its conditions are separate claims.

### Q3. How are coverage inventories discovered?

**Alternatives:** Explicit declarations, source or framework analysis, runtime discovery, or reconciled combinations.

**Benefits and risks:** Declarations are portable but omit what nobody records. Static discovery finds unexecuted surfaces but depends on stack knowledge. Runtime discovery observes actual behavior but misses unexercised paths. Combining them adds reconciliation work and can still leave blind spots.

**Evidence needed:** Seed undeclared surfaces, unobserved background work and incomplete discovery in E1 and E2. Determine whether each method exposes a gap or honestly reports unsupported scope. Track inventory recall against the experiment's known surfaces and test whether a human can interpret the stated limit.

### Q4. What can subjective obligations promise?

**Alternatives:** Limit enforceable obligations to machine-checkable criteria; permit explicit human assessments; or separate measurable constraints from a broader judgment supported by a rubric and observed use.

**Benefits and risks:** Automation gives repeatable checks but may replace the actual goal with a convenient proxy. Human judgment can address usability and visual intent but varies and costs attention. A mixed approach may be useful while leaving a residual judgment that must remain visible.

**Evidence needed:** In E2, compare how owners assess the same usability goal using automated criteria, a disclosed rubric and an observed task. Record agreement, reasons, time and whether the report accurately describes the evidence. Do not manufacture an automated pass for a judgment that was never made.

### Q5. How should Obligated be distributed?

**Alternatives:** A portable definition and agent instructions; an installable tool; or a portable core with optional tooling.

**Benefits and risks:** Instructions are adaptable but may drift in interpretation. A tool can make initialization and accounting consistent but adds implementation and compatibility obligations. A combination may help adoption while creating two authorities unless their responsibilities are clear.

**Evidence needed:** Following the core experiments, compare representative bootstrap tasks for setup effort, semantic consistency, update behavior and owner comprehension. A design exercise or walkthrough can precede any packaging prototype. Defer product commands and schemas until the responsibilities are understood.

### Q6. Which IMP practices become requirements?

**Alternatives:** Adopt relevant IMP policies literally; preserve their intent with stack-dependent methods; or make stronger practices explicit project options with visible assurance differences.

IMP Rule 26 advocates retaining only tests that detect something no other test detects. Covenant documents warnings for tests without unique mutation kills, while its convention preserves contract examples rather than deleting them to satisfy a tool. Literal test deletion therefore requires a policy decision. [IMP rules](https://impatientprogramming.org/rules/), [Covenant mutation testing](https://github.com/tools4imps/covenant#mutation-testing), [contract-test convention](https://github.com/tools4imps/covenant/blob/main/docs/contract-convention.md#contract-tests)

**Benefits and risks:** Strict mutation policies can reveal weak tests, but the available mutation operators and equivalent faults affect the result. Removing a semantically valuable example because it lacks a unique kill can reduce the retained explanation of intent.

**Evidence needed:** In E1 and E2, inspect cases where useful examples have overlapping kills or no applicable native mutation operator. Compare fault detection, semantic coverage and execution cost before choosing requirements or exception policies.

### Q7. What exactly must be regenerable?

**Alternatives:** Source and verification artifacts; a runnable local application including configuration, schemas and migrations; or a larger operational bundle including deployment and recovery instructions.

**Benefits and risks:** A narrow boundary is easier to test but can hide indispensable setup. A broad boundary addresses real operation but depends on data, service availability, credentials and environment facts that a contract cannot invent. Schema recreation and recovery of existing user data are different promises.

**Evidence needed:** E2 starts from an empty workspace and explicitly provisioned dependencies. Record every external input required to run, and distinguish fresh initialization from reading a retained data fixture or upgrading an existing format. Decide later which of these responsibilities Obligated must require versus allow projects to define.

### Q8. What should regeneration preserve about design?

The owner raised a distinction between defining the contract of a problem's solution and requiring a complete new design for each regeneration. Recreating implementation requires making implementation choices; it does not inherently require rediscovering the product or discarding accepted design decisions.

**Alternatives:** Preserve only agreed observable promises; also preserve selected product and architectural constraints; or retain a fuller design record with explicit permission to revisit some choices. These can apply differently to different decisions. None is selected here.

| Design knowledge | Question for the contract |
| --- | --- |
| Product experience, workflows and visual choices | Which aspects are commitments that the owner expects to survive? Can approved reference artifacts express them? |
| Interfaces, persisted formats and operational constraints | Which choices are relied upon by users, other systems or deployment environments? |
| Architecture decisions and rejected approaches | Which decisions remain binding, which are conditional, and which merely explain previous reasoning? |
| Internal organization and implementation details | Which choices can a fresh generation make freely within the agreement? |

**Benefits and risks:** Preserving a detailed blueprint can constrain future implementations unnecessarily. Preserving only outcomes can lose important product choices or repeat expensive mistakes. Retaining a reason without identifying its authority can turn historical advice into an accidental permanent constraint. Framework agnosticism of Obligated's system definition does not prevent an individual project from recording a justified stack-specific constraint.

**Evidence needed:** In E2, compare an internally redesigned implementation that preserves agreed behavior with one that changes a user-facing design choice. Establish which changes the owner intended to permit. Give regenerators a prior decision whose premise has changed and observe whether they preserve, question or silently discard it. Assess whether a short generation-specific implementation plan is useful without imposing a complete new human-led design exercise.

### Q9. Which formats support review, composition and execution?

The user identified YAML's combination of human readability, machine readability and composability as particularly relevant. Evaluate it as a possible authoritative source, not merely supporting configuration. The fact that this discovery is Markdown does not choose the project's contract format.

Separate four roles: the authoritative agreement people review or edit; its parsed representation; executable enforcement; and the rendered evidence people inspect. One format can serve several roles, or derived representations can serve different roles. Multiple representations must not become independently maintained versions of the same promise.

| Format | Benefits for this problem | Tradeoffs and relationship to execution |
| --- | --- | --- |
| Markdown | Readable narrative, rationale, examples, links and design references; supports structured fenced blocks. | Machine interpretation needs agreed document conventions or embedded structure. Markdown formatting defines no application-checking semantics. [CommonMark](https://spec.commonmark.org/0.31.2/). |
| YAML | Readable structured obligations, nested records and sequences, multiline prose, and reuse through references or aliases. A strong candidate for composing contract modules. | Cross-file imports, parameters and contract combination need defined application rules. Native aliases reference prior anchors within a document. Parser behavior and the supported data subset need examination. [YAML specification](https://yaml.org/spec/1.2.2/). |
| JSON | Small language-independent data model suited to interchange, structured examples, results and schema validation. | Quoted keys and escaped multiline prose add authoring friction; standard syntax has no comments. Structure alone provides no meaning for project actions or assertions. [JSON standard](https://www.rfc-editor.org/rfc/rfc8259). |
| HTML | Rich rendered review, navigation, interaction and visual design references. | Source includes presentation markup; scripts and presentation can complicate semantic review. A runnable page does not automatically verify an application. Evaluate authoritative HTML separately from HTML generated as a review view. [HTML standard](https://html.spec.whatwg.org/). |

**Composition to investigate:** Combining Obligated's base enforcement obligations, shared policies and domain-specific contracts; splitting large contracts into manageable documents; applying one reusable contract to several entities; and relating component promises to system promises. YAML can express these relationships, but Obligated must define their semantics. Reuse must preserve the identity and provenance of obligations and make conflicting or weakened promises visible. No import, inheritance or override policy is selected here.

**Runnability to investigate:** An engine must know what actions, observations and constraints mean. Schema validation can establish that a contract record has the required structure and valid field values; it cannot establish that the application fulfills the described promise. Cucumber illustrates the separate step of connecting scenario text to executable definitions. [JSON Schema overview](https://json-schema.org/overview/what-is-jsonschema), [Cucumber step definitions](https://cucumber.io/docs/cucumber/step-definitions/)

Two execution approaches remain open: portable rules with defined executable semantics, and readable promises translated into generated native checks. A mixed approach is possible. Choosing YAML or Markdown alone does not choose between them.

**Meaning preservation to investigate:** Use cases that distinguish plausible readings of the same wording. An application-process restart and a storage-service restart are different durability conditions. An authenticated reader and the record's owner are different authorization conditions. Freeze the chosen interpretation before generation and include correctly tagged checks that implement the wrong one. Ambiguous wording should produce a question, not an unacknowledged interpretation presented as agreement.

**Expressive rendering:** The owner raised whether contracts would benefit from diagrams such as Mermaid. Structured authoring and expressive review can coexist. YAML can contain multiline text or references to companion artifacts, while Mermaid renders textual definitions into diagrams. These capabilities do not require selecting Markdown as the authoritative contract format. [YAML block scalars](https://yaml.org/spec/1.2.2/#81-block-scalar-styles), [Mermaid introduction](https://mermaid.js.org/intro/)

Three diagram roles deserve separate evaluation:

- A generated view of contract data, such as the scope hierarchy, dependency relationships or allowed state transitions. One underlying model can support both visualization and generation of checks, provided its execution meaning is defined.
- An authored explanation, such as a sequence diagram illustrating a decision. It should identify what it explains and should not silently add or override promises.
- An authoritative model or design reference. If its content defines required behavior or appearance, its authority and assessment method must be explicit. Parsing or rendering Mermaid syntax alone does not establish application conformance; interpreting a supported model subset would be additional system behavior.

A proposed direction is YAML as the authoritative structured source with a generated review view containing diagrams, readable obligations and evidence. This remains a proposal. Evaluate whether it improves understanding without requiring duplicate manual maintenance of the same facts in YAML and diagram text. Independently authored explanatory diagrams may still be useful where generation from a model is unsuitable. [Mermaid state diagrams](https://mermaid.js.org/syntax/stateDiagram.html)

**Evidence needed:** Encode the same disclosed obligations in candidate formats while holding semantic content constant. Compare owner review and editing, machine validation, module composition, change diffs and regeneration interpretation. Include a reusable persistence promise, a conflicting shared policy and an approved design reference. Check whether the rendered view exposes every authoritative condition. Keep this syntax comparison separate from Q1's comparison of how much semantic material survives regeneration.

### Q10. How do nested contracts form a comprehensive system agreement?

**Confirmed direction:** Systems, subsystems and modules can have contracts of their own. Their obligations contribute to the system contract. Namespacing and nesting are candidate mechanisms; exact syntax and composition semantics remain open.

**Alternatives:** A hierarchy organized by logical responsibilities, a hierarchy tied to required implementation modules, or a model that explicitly binds only selected contract boundaries to implementation boundaries. The relationship may constrain design differently at different levels.

**Benefits and risks:** Local contracts make responsibilities reviewable and support focused regeneration. A strict copy of the current source tree could preserve incidental architecture and make cross-stack generation harder. A purely logical hierarchy needs a visible mapping to the actual application so missing implementation areas do not escape coverage.

The following composition questions need separate answers:

| Question | Failure to investigate |
| --- | --- |
| How are obligation identities qualified and preserved through moves or renames? | References break or reports count one promise several times. |
| Which parent constraints apply to descendants, and how is applicability shown? | A child silently omits a system promise, or receives a promise irrelevant to its boundary. |
| How are dependency assumptions and cross-subsystem interactions expressed? | Every local contract passes while an interaction violates a system promise. |
| What contributes to each scope's verdict and coverage? | All-green children hide missing system-level evidence, or repeated views inflate accounting. |
| What context is assembled for partial regeneration? | A module is rebuilt without the parent constraints or dependency promises needed to integrate correctly. |
| Are combined promises and assumptions mutually consistent and achievable? | Local success depends on contradictory conditions or scenarios that cannot occur. |
| What happens when one contract changes its guarantees or assumptions? | Its own acceptance is mistaken for evidence that unchanged consumers still work with it. |

**Example:** Storage may correctly preserve a committed record, while an editor displays "Saved" before the storage operation succeeds. Each module could satisfy an incomplete local contract, while the system violates the promise that an acknowledged save survives restart. The comprehensive contract needs evidence for that interaction; nesting passing local results is insufficient by itself.

**Evidence needed:** Extend E1 with repeated local obligation names, a cross-scope reference, a moved contract and a missing child result. Add contradictory parent/child promises and circular assumptions in which each component presumes the other establishes a necessary condition that neither establishes. Evaluate whether inconsistency or lack of support is exposed, including honest inability to decide; do not assume arbitrary natural-language contradictions are mechanically decidable.

Extend E2 with the acknowledged-save interaction and partial regeneration that changes a dependency promise while local checks remain green. Record which consumers, parent obligations and prior evidence are affected, and identify the contract versions evaluated together. Whether compatibility must be preserved or coordinated contract changes are permitted is a project-policy decision, not a universal default.

### Q11. Who is responsible for establishing an obligation's conditions?

**Alternatives:** Describe only system-level outcomes; make caller assumptions and supplier guarantees explicit at each boundary; or combine public outcome promises with selected internal responsibility agreements.

**Benefits and failure modes:** Boundary agreements support local reasoning, but a component can appear correct by assuming away the case the system must handle. Assuming valid input inside Storage does not discharge a public promise to reject invalid input safely. An unmet assumption may mean a caller violation, an expected fault scenario or insufficient evidence; these are not interchangeable.

**Evidence needed:** Use E0-A to trace one invalid request through the public boundary, Records and Storage. Identify who establishes each condition, what evidence supports it, and what must happen when it is false. Include an assumption that nobody establishes and a legitimately excluded environment condition. Check whether the review distinguishes unsupported guarantees from observed violations without automatically excusing the whole system.

**Choice to work through:** Which responsibilities require a shared language meaning, and which can remain project-defined agreements?

### Q12. What does an obligation leave unchanged or unconstrained?

**Alternatives:** Permit unmentioned effects; permit only declared effects within an explicitly bounded scope; or require each relevant boundary to state its policy while marking unresolved cases.

**Benefits and failure modes:** Broad freedom permits new designs but may admit unwanted side effects. Restricting effects can protect users and consumers but requires a meaningful boundary and observation method; an incomplete effect inventory cannot justify a universal absence claim. Listing every implementation detail could also freeze incidental design.

**Evidence needed:** In E0-B, compare a save that changes only its target record with saves that alter another record or transmit contents externally. Show required behavior, explicit prohibitions, deliberate freedoms and unresolved expectations separately. Evaluate both an effect that is observed and an area the chosen observer cannot inspect. Do not infer either a violation or permission solely from an unmapped surface in a coverage report.

**Choice to work through:** Is the policy uniform, selected per contract boundary, or left open until a relevant effect is discovered? No default is selected here.

### Q13. What makes a regenerated implementation a compatible replacement?

**Alternatives:** Preserve only the existing explicit promises; add an agreed account of behavior relied upon by consumers; or require closer observable equivalence over a declared boundary. Each approach must distinguish a compatible replacement from an intentionally changed agreement with coordinated consumer updates.

**Benefits and failure modes:** Preserving explicit promises leaves design freedom but exposes the cost of missing assumptions. Preserving every old observation can freeze incidental behavior or bugs. Approval of a provider's new contract alone does not establish that unchanged consumers remain supported. Requiring extra caller work or returning fewer promised outcomes can break compatibility while a provider's own new checks pass.

**Evidence needed:** Use E0-C to compare an internal storage redesign with new input restrictions, retry requirements and weaker acknowledgment. Establish the allowed behaviors before evaluation; assess provider promises, consumer assumptions and system outcomes together. Repeat with one intentionally unspecified ordering and one agreed ordering. Record undecidable or insufficiently described comparisons rather than assuming a universal automatic compatibility checker.

**Choice to work through:** Which existing dependencies and product choices are commitments, and which variations may regeneration introduce? This develops Q8's design question and Q10's composition question.

### Q14. How do we discover an inadequate but faithfully enforced contract?

**Alternatives:** Owner review of the written promises; structured intended-use and misuse scenarios; constructive challenges that satisfy the wording while producing an unwanted result; or a combination with stakeholder observation and feedback.

**Benefits and failure modes:** Constructive challenges expose omissions but can become an endless search or reflect a reviewer's preferences rather than the owner's intent. Multiple stakeholders can also disagree about the desired outcome. A newly discovered expectation must not become a hidden criterion against which an earlier implementation is declared nonconforming.

**Evidence needed:** Use E0-D to construct a deletion behavior that satisfies a deliberately narrow draft while leaving recoverable copies. Ask the owner to assess suitability, explain the intended use and identify whose expectations matter. Distinguish an existing violation, an ambiguous agreement, a missing promise and an acceptable tradeoff. If revision is wanted, record the new meaning and affected evidence before retesting. Measure omissions found and resulting clarity, not a claimed percentage of all possible requirements.

**Choice to work through:** What amount of contract validation should bootstrap require, and who can resolve conflicting product expectations? Human approval of substantive changes remains confirmed; a universal review ceremony is not proposed.

### Q15. Which kinds of promises can share the language and evidence model?

**Alternatives:** Begin with a bounded set of behavioral claims; define a broader semantic core with explicit evaluation capabilities; or allow project-defined claim kinds with disclosed interpretation and evidence methods.

**Benefits and failure modes:** A narrow scope is easier to validate but may omit central product goals. Broad expressiveness can exceed what ordinary tools can establish. Extensions preserve flexibility but risk recreating incompatible meanings. A common result format must not flatten a bounded observation, statistical estimate, formal argument and human assessment into equivalent guarantees.

**Evidence needed:** Work through E0-E's concurrency, recovery, latency, diagnostic privacy and usability cases on paper. For each, state the scope, allowed outcomes, assumptions, observations, evidence limitations and method of deciding sufficiency. Include two evaluators that use different denominators or observation boundaries and appear to agree. State which claim kinds remain unsupported before selecting a prototype slice.

**Choice to work through:** Which meanings must every realization preserve, which need optional capabilities, and which remain outside the first supported scope? Supporting every kind is not a prerequisite for E1 or E2.

### Q16. Does enforcement assess behavior, control it, or both?

**Alternatives:** Produce conformance evidence for a human or external workflow; also support declared acceptance gates; or accommodate runtime prevention, monitoring and response obligations. These responsibilities can coexist without being supplied by one universal tool.

**Benefits and failure modes:** Evaluation alone has a clear boundary but does not block an unsafe action. A gate can block release without preventing a later runtime violation. A monitor can detect a problem after an irreversible effect. Operational safeguards introduce their own availability, bypass, response and evidence obligations. Failure to observe an environment assumption must not silently become evidence that it holds.

**Evidence needed:** E0-F compares a test report, a release gate, a runtime authorization check and a detection-only monitor against the same denied-read promise. Trace what each can establish or prevent and what happens if its dependencies fail. Consider a changed operating condition after a successful evaluation and record which claim needs reevaluation, observation or an agreed response.

**Choice to work through:** Must Obligated require any operational protection, or describe it only when a project promises it? Gate policies, deployment automation, monitoring cadence and automatic incident responses remain unselected.

## 9. Experimental design

These are proposals for future exercises and experiments. No prototypes have been built and no languages have been selected. Begin with E0 to establish a small agreed meaning before testing generation in E1 or E2.

### 9.1 E0 — Work through one complete contract example

**Purpose:** Trace a small solution from intent through nested promises, evaluation, review and regeneration. This is a paper exercise, not a prototype or an accepted product contract.

**Candidate intent:** A small records app should preserve acknowledged work, reject invalid edits without damaging existing data, and restrict reading to the record's owner. Use two logical subsystems, Access and Records, with a Storage module under Records. This example does not decide whether every generated project must preserve that implementation structure.

The following identifiers and interpretations are illustrative:

| Owning scope | Candidate promise | Candidate observations |
| --- | --- | --- |
| System | Once the app acknowledges a successful save, those contents survive an application-process restart while storage remains intact and no later agreed edit or deletion supersedes them. | Save through the user-facing boundary, observe acknowledgment, restart the app process, and read back the contents as the owner. |
| Records | An edit with an empty title is rejected; the previously saved record remains unchanged and no save success is acknowledged. | Compare state before and after a rejected edit, including the user-visible outcome. |
| Records / Storage | A reported successful commit makes the supplied contents readable after the app process restarts, under the stated storage conditions and without a later superseding write or deletion. | Exercise the declared storage boundary and read back after restart. This local evidence contributes to, but does not replace, the system acknowledgment check. |
| Access | A signed-in user who does not own a record cannot read its contents through the app's read operation. | Establish Alice as owner; verify Alice can read and signed-in Bob cannot. |

**Ambiguity exercise:** Start with the draft "Records are private." Compare owner-only access with access by any authenticated user. The Access row is one possible resolution; a real experiment must obtain agreement before using it as ground truth. Similarly, specify what is restarted and which storage conditions remain assumed for durability. Do not let generation silently resolve either question.

**Representation and review:** Sketch the agreed version in YAML, with scope ownership, references and readable interpretations. Sketch a rendered view of the same information, including the save sequence and links from promises to evidence. Identify which design decisions are binding and which merely explain the example. Neither sketch selects the final schema or mandates a rendering technology.

**Verdict exercise:** Give the example passing local storage results but system evidence showing acknowledgment, a failed write, an app-process restart and readback missing the acknowledged contents while storage remains intact. The missing contents violate the system promise even though the local storage promise may hold. Ordering alone is not decisive: an implementation might have already committed the contents through a durable journal or another mechanism. Separately, give both application and checker the authenticated-reader interpretation; an independent Bob-read case must expose the mismatch with an agreed owner-only promise.

**Exercise accounting:** Identify the proposed required situations for each runtime promise: acknowledged contents present during restart, a rejected invalid edit against existing state, and both owner and non-owner reads. Contrast these with a run containing only successful writes or only the owner's reads. Show what was declared, encountered, checked and challenged. If a failed-write recovery promise is added, make its fault and recovery assumptions explicit before treating the scenario as required.

**Regeneration exercise:** Assemble the context needed to regenerate Records: its nested promises, the applicable system acknowledgment promise, relevant Access interfaces or assumptions, environment facts and design decisions. List which material each experimental arm may retain. Describe the native checks and coverage observations that must be recreated without writing them yet.

The following extensions are discussion exercises, not additions to an accepted contract. Their alternatives may be incompatible. Select and agree a bounded subset before using it to judge generated software; do not silently turn an open question into a required check. E0-A through E0-F are document references, not a proposed contract identifier syntax.

#### E0-A — Trace responsibility across a boundary

**Situation:** Alice submits an empty title for an existing record. Compare two possible arrangements: Records validates the public request before calling Storage, or Storage accepts unvalidated requests and returns a defined rejection. Either may support the public outcome; the design remains open.

Trace the submitted request, the validation decision, any Storage call, the response and persisted state. If Storage assumes a validated title, identify the caller responsible for establishing that fact. A local Storage check using only valid titles cannot establish the system's invalid-input behavior. If invalid input reaches Storage outside its declared guarantee, the public rejection promise still needs evaluation at the public boundary.

**Challenge:** Both Records and Storage assume the other performs validation. Observe whether an invalid request changes state or receives a success acknowledgment. Distinguish a demonstrated public violation from an unsupported local assumption, even if each local test suite is green. Also consider a storage outage: if failure handling has not been agreed, record that gap rather than inventing an error response.

**Open discussion:** Which boundaries carry assumptions? Who establishes them? Which invalid conditions must the system handle, and which environmental conditions limit a particular guarantee? Capture the local choice and its evidence without requiring every project to use the same validation architecture. This investigates Q11.

#### E0-B — Examine successful operations with extra effects

**Situation:** Saving Alice's record produces the expected acknowledgment and durable contents. Compare three variants: it also updates explicitly permitted audit metadata; it changes an unrelated record's previously unspecified view counter; or it sends the saved contents to an external diagnostic service.

The positive save observations alone do not settle these extra effects. First check whether another existing promise already constrains them. For example, losing another record's acknowledged contents could violate durability; that is not merely an unspecified effect. For genuinely unaddressed behavior, the owner may prohibit it, deliberately permit it within a stated boundary, or leave it unresolved.

**Candidate policies to compare:** A save may change only the target contents and named metadata; a save may have other effects unless prohibited; or each effect boundary has an explicit policy. None is selected. Even a restrictive policy needs a scope: persistent application state, outbound messages, diagnostics and resource use are not automatically observed by the same mechanism.

**Evidence exercise:** Review before/after state and captured outbound activity in a controlled environment. Show which sinks and state areas were inspected and which were invisible. Include both a harmless permitted effect and a prohibited one after the policy is agreed. Failure to observe an effect is not proof of its universal absence.

**Open discussion:** What does silence mean at each boundary, which effects matter to the owner, and what evidence would be sufficient? This investigates Q12 without requiring an exhaustive list of every internal operation.

#### E0-C — Compare replacements from the consumer's perspective

Keep the system's candidate save promise visible while comparing the following replacements. Do not judge them merely by whether the regenerated provider's own tests pass.

| Replacement | Meaning needed before classifying it |
| --- | --- |
| Storage changes its internal representation or uses a durable journal. | Are any format or architecture choices binding? If not, assess the same promised outcomes at the declared boundaries. |
| Storage now requires callers to supply an additional field or perform retries. | Did the prior agreement promise support for the old inputs and interaction? If so, unchanged consumers may no longer satisfy the new preconditions; otherwise the reliance may expose a missing promise. |
| Storage acknowledges receipt before durable commit. | Can the consumer distinguish receipt from durable completion and delay user-visible success accordingly? The provider change alone is not an observed system violation. |
| Records returns a different listing order. | Is order explicitly promised, intentionally free, or an unresolved product expectation? Prior observed order alone does not answer that question. |

**Evidence exercise:** Record accepted inputs, caller duties, acknowledgment meaning and observable outcomes for the selected baseline. Exercise an unchanged consumer against both implementations. Include one permitted internal redesign, one broken agreed guarantee and one genuinely unspecified variation. A requirement for extra caller work is incompatible only where it contradicts the accepted interaction or another promise; do not invent that interaction retrospectively.

**Open discussion:** Which variations preserve the agreement, which require a coordinated change, and which reveal insufficient definition? Compatibility findings concern the stated scope and observations, not every possible difference between implementations. This connects Q13 with design preservation and partial regeneration.

#### E0-D — Construct an unwanted product that follows the draft

**Deliberately narrow candidate addition:** "After deletion, the record no longer appears in the owner's normal list." This wording is for analysis, not an agreed deletion policy.

Compare an implementation that removes the live record with one that hides it from that list but retains recoverable copies. Both can satisfy this particular wording. Check other applicable promises before claiming either conforms to the entire contract. The durability example already refers to an agreed deletion superseding a save; what deletion authorizes remains to be defined.

Give the owner an intended-use scenario: a person deletes sensitive contents because they no longer want the service to retain them. Also present a competing need for accidental-deletion recovery. These are proposed stakeholder concerns to discuss, not facts about this project's users or hidden requirements.

**Review exercise:** Decide whether each outcome is suitable, explain the reason and locate any existing promise it violates. If the problem is missing intent, propose revised wording covering the relevant copies, retention interval, backups, exports and external dependencies. Do not claim immediate erasure of inaccessible third-party copies. If recovery and erasure conflict, record the tradeoff for an authorized human decision.

**Open discussion:** What does deletion need to accomplish, whose expectations govern, and which consequences must be communicated? Record an accepted revision as a new baseline with new evidence needs. A previously faithful checker is not defective merely because the agreement later becomes stronger. This investigates Q14 and creates a repeatable contract-validation exercise.

#### E0-E — Test the vocabulary against different kinds of promises

These candidate claims extend the same records domain. They are paper examples; none selects thresholds, adds a mandatory capability or commits the prototypes to implementing it.

| Kind and candidate claim | Concrete challenge | Meaning and evidence to work through |
| --- | --- | --- |
| Concurrent updates: acknowledged changes are not silently lost. | Alice edits the same starting version in two sessions; both receive success but only one change remains. | Decide whether rejection, merge or an explicitly disclosed overwrite is allowed, what acknowledgment means, and which update supersedes another. Record the action history and final state. Serial execution alone does not exercise the conflict. |
| Bounded recovery: pending work reaches an agreed outcome within a stated interval after recovery conditions hold. | Restore Storage after an outage; one save finishes while another remains pending. | Define the pending-work set, timing origin, dependency assumptions and allowed outcomes, including whether explicit failure counts as resolution. One completion cannot stand for every pending operation. |
| Latency: a chosen proportion of eligible requests completes within a chosen duration under a declared workload. | A report reaches its target by excluding slow failures or timing only the Storage call. | Agree the population, request boundary, workload, environment, duration and handling of failures/timeouts. Distinguish a sample result from a broader statistical claim; record the uncertainty and method needed for that claim. No numeric target is selected. |
| Diagnostic privacy: record contents do not enter specified diagnostic sinks. | The app denies Bob's read but writes a request body containing Alice's contents to a log. | Define protected content, transformations and diagnostic boundaries. Check representative failure paths and state unobserved sinks. The read-operation promise alone does not establish this broader privacy claim. |
| Usability: an intended user can complete the primary task without assistance. | All automated interaction checks pass, but a participant cannot recognize whether a save succeeded. | Agree the task, participants, starting knowledge, assistance rule and assessment method. Keep observed human performance distinct from proxies such as the existence of a button. |

**Open discussion:** For each claim, choose whether it belongs in the example, identify the meaning that must survive regeneration, and describe the support required from a checking method. Compare two interpretations that could both produce green reports, such as all requests versus successful requests in the latency denominator. Unsupported evidence remains visible; a common encoding does not make these claims equally decidable or equally demonstrated. This investigates Q15 alongside Q4.

#### E0-F — Separate a verdict from operational protection

**Situation:** Use the owner-only read promise, assuming that interpretation is selected. Compare four mechanisms without assuming Obligated must supply all of them:

| Mechanism | What to examine |
| --- | --- |
| A conformance test attempts Bob's read and reports the outcome. | Does it detect an observed violation for the evaluated version and environment? Its report alone neither blocks release nor prevents a later read. |
| A release gate consumes the report. | Does the gate honor evidence identity and the agreed policy for failure or missing evidence? A blocked release is not evidence of runtime prevention. |
| A runtime authorization check mediates reads. | Does it prevent the disallowed operation at the promised boundary, including relevant alternate paths and dependency failures? Merely installing the check does not establish its effectiveness. |
| A monitor observes reads and alerts afterward. | Does it detect the event and perform any separately promised response? An alert after disclosure cannot establish that disclosure was prevented. |

**Change exercise:** An evaluated version passed under one authorization configuration. Later, a configuration change or unavailable identity dependency affects a guarantee's assumptions. Identify which evidence no longer supports the current claim, what can be observed and whether any response has been agreed. Do not invent an automatic shutdown or fail-open policy; any selected response must be assessed against the other accepted promises.

**Open discussion:** Which responsibilities belong to Obligated's reusable definition and which remain project choices? How should the owner see a violated promise, an unknown assumption and a functioning safeguard as different facts? This investigates Q16 without introducing deployment or incident-management tooling.

**Outputs for the extended E0:** A bounded owner-agreed semantic baseline, an interpretation and evidence account for each selected promise, explicit unknowns, a review sketch and input manifests for later experiments. For each discussion case, record the alternatives considered, any local decision, its authority and rationale, remaining questions and the evidence needed. All six extensions are currently open. A local choice must not silently become a universal language rule.

Keep contract adequacy, interpretation fidelity, implementation conformance and operational protection distinguishable in the review. Before generation, freeze only the selected agreement and its evaluation criteria; retain unresolved cases as questions or explicitly excluded study scope, not passing obligations. Completing this paper exercise does not establish that any implementation or checker works.

### 9.2 Experimental arms and shared controls

Keep the retained-input comparison explicit. All arms receive the same disclosed promises, system definition, intent, decisions, chosen-stack constraints and allowed ordinary tooling. No arm receives old application implementation. The independent evaluation cases remain separate from generation inputs.

| Arm | Additional retained material | What it investigates |
| --- | --- | --- |
| A — Requirements and decisions | No preserved example, model or executable-check artifacts. | Sufficiency of the written agreement and context. |
| B — Portable expectations | An identified set of language-neutral examples, fixtures, reference models or known violations. | Whether additional semantic material improves regeneration. Use separate variants if these additions need to be compared individually. |
| C — Preserved-checker control | The material in a selected B variant plus an existing native checker, its contract tests and reporting needed to run it in the same stack. | Additional risk and cost of recreating enforcement. C deliberately does not fulfill R4 and is not a candidate product solution. |

Use C when a comparable checker is available and independently evaluated; otherwise report the control as unavailable. A preserved checker is not automatically correct. Ensure it does not import excluded old application implementation. Comparisons with C occur within a compatible stack. Any extra semantic information embedded in its checks must be recorded; differences cannot automatically be attributed solely to executability. The control is not a prerequisite for testing A or B.

Apply these controls to E1 and E2:

1. **Freeze the agreement and evaluation before generation.** Publish the obligations and acceptance rules. Prepare independent concrete evaluation cases, expected outcomes and inventory ground truth before inspecting generated outputs.
2. **Separate generation inputs from evaluation material.** A requirements-only arm does not receive preserved example artifacts. Other arms receive an explicit subset of portable examples or models. Held-out cases test disclosed requirements; they must not introduce secret promises.
3. **Generate in fresh isolated workspaces.** Permit the chosen stack's ordinary tooling and declared dependencies. Exclude old application code, old native checks, prior result reports, history, shared generation transcripts and reusable implementation artifacts. C is the explicit exception for its preserved checker bundle only; prior results are never fresh evidence. Record the allowed input bundle and relevant environment.
4. **Keep prompts and interventions comparable.** Record agent and tool versions where available, generation instructions, resources used and every clarification. Additional portable material must clarify the same requirements; if it introduces new behavior, record a specification difference rather than attributing the effect only to representation. Count a needed contract clarification as evidence about insufficiency. If agreement changes substantively, evaluate a newly identified baseline across the compared arms.
5. **Separate isolated faults from shared mistakes.** First change one application, checker, inventory or reporting behavior at a time. Then introduce a coordinated application/checker misunderstanding of a disclosed promise as a distinct challenge class. Retain the unchanged baseline for comparison. Confirm that a seeded fault is active and meaningful before treating it as a failed detection.
6. **Measure acceptance as well as rejection.** Include valid boundary behavior and acceptable alternative implementations. An evaluator that rejects everything is not successful.
7. **Use independent evaluation without fixing production architecture.** Experiment-owned evaluation artifacts may be executable and trusted for that study. They are not a decision that each generated project must permanently retain those artifacts or adopt a universal runner. Record how that evaluator itself was checked.
8. **Repeat before generalizing.** Record individual runs and avoid selecting only the best generation. Choose repeat counts, retry policies and resource budgets in an experiment protocol before execution; this discovery does not set arbitrary success percentages. Evaluate the baseline before revealing failures, and record repair results and costs separately from first-attempt outcomes.
9. **Qualify the exploration and replay.** Record workload, required situations, fault and recovery assumptions, budget and available replay information. Deliberately amplifying an allowed fault is different from changing the application's promised behavior. Compare evidence under known conditions rather than treating equal wall-clock time or a shared random seed as equivalent exploration across stacks.

### 9.3 E1 — Regenerate Obligated's enforcement machinery across languages

**Question:** Can one portable definition lead to native implementations with consistent enforcement, accounting, coverage and failure semantics?

**Design:** Generate a minimal realization of the candidate enforcement obligations in multiple languages with different tooling characteristics. This is an experiment on the machinery's portable meaning, not a commitment that the shipped product must have several implementations. The language choices remain a later experiment-design decision.

Use a small example contract and a controlled application boundary with known promises, surfaces and violations. Regenerate all native checking and reporting code in A and B; use C only as the separately identified preserved-checker control. Compare the arms using the same public agreement and held-out evaluations. A later round may investigate whether the generated machinery can govern its own contract; avoid allowing that self-report to serve as the only evaluation.

Include a small meaning-preservation set: a correctly tagged check of the wrong interpretation, an ambiguous promise requiring clarification, and a clearly specified promise for which application and checker share the same error. Freeze the correct meaning before evaluating the latter cases. Include a contradictory parent/child agreement and an unsupported circular dependency assumption; record whether the approach detects the problem, requests clarification or lacks a method to decide.

Add a declared runtime check whose required condition is never encountered and an optional condition explicitly allowed to remain unencountered. Distinguish their evidence states. Exercise the collector with a missing encounter record even though the declaration remains present, and with a seeded fault that never reaches its triggering situation. These cases test the portable meaning of coverage and sensitivity without selecting a universal instrumentation mechanism.

After selecting an E0 subset, extend the controlled cases with its agreed responsibility and effect policies. Test whether an unmet component assumption is incorrectly converted into system-wide success, a deliberately allowed variation is rejected, or an unsupported kind of evidence is reported as established. Distinguish the machinery's ability to represent a claim from its ability to evaluate that claim. Open E0 alternatives are not hidden conformance requirements.

**Inspect:** Whether missing required evidence is noticed; whether a skipped or failing required check disappears; whether duplicate evidence inflates results; whether a valid result is rejected; whether a stale report is accepted; whether a new declared-in-scope surface appears as a gap; and whether deliberate faults receive the right interpretation.

**Outputs:** An obligation-by-obligation comparison, challenge outcomes, inventory omissions, unsupported capabilities, generation questions, input manifests and human assessment of the reports. Differences should be traced to specification ambiguity, tooling limits or implementation defects rather than collapsed into a single winner.

### 9.4 E2 — Regenerate a small stateful web application and all enforcement

**Question:** Does the machinery support credible contract-centered acceptance of real application behavior across state, failure and restart boundaries?

**Candidate example:** A small record-management app in which users create, edit, list and remove persisted records. This domain is illustrative; exact product promises require agreement before execution. Useful scenarios include invalid input leaving state unchanged, successful writes surviving restart, explicit handling of a failed write, and defined behavior for conflicting updates.

Generate both the app and all executable contract machinery in A and B; C preserves its checker while regenerating the app. Regeneration occurs within each chosen stack; cross-stack migration of an existing app is not required. Evaluate through actual user or public application boundaries where the promise concerns those boundaries. Component checks may contribute evidence but must identify their narrower scope.

**Inspect:** Durable state after restart; state transitions and action histories; invalid inputs; failure behavior; the distinction between a successful response and a committed effect; and undisclosed surfaces or effects. Use synthetic state and controlled dependencies so the experiment cannot affect production data.

Include partial regeneration that changes a dependency promise while its local checks remain green. For example, a Storage contract is changed from a committed-write acknowledgment to an accepted-for-later-write acknowledgment while the system's save promise stays unchanged. Keep a consumer that treats that return as durable, interrupt before deferred commit, and observe whether acknowledged contents survive restart. Make the contract change visible. Evaluate whether affected consumers and prior evidence are identified; distinguish an unsupported claim from an observed violation. A provider change by itself is not proof of failure, and a consumer that correctly waits for durable completion may still conform.

Add a maintenance sequence: establish detection of a known violated promise, assess a proposed fix, then regenerate the app and enforcement and reassess. In the fixed and regenerated versions, independently observe that the relevant semantic situation still occurs. Include a misleading "fix" that only prevents the workload from exercising the case. Use declared recovery conditions when evaluating progress after faults; one successful recovery does not establish every operation's completion. Evaluation-only native patches stay outside A/B generation inputs. Manifests select replay material only within each arm's permitted categories; allowing otherwise excluded artifacts creates a separately identified variant rather than silently changing A or B.

**Subjective-obligation study:** Add a candidate goal such as completing the primary task without assistance. Compare proposed machine criteria, a human rubric and observed use. Disclose the task and rubric; vary concrete cases or participants without hiding required behavior. Where practical, blind reviewers to the generation arm and record individual judgments and disagreements. Examine what each assessment can support before deciding whether these obligations belong in the enforceable contract.

**Extensions after agreement:** Select a bounded subset of E0-A through E0-F rather than implementing all of them by default. Useful comparisons include public invalid-input handling despite local valid-input assumptions, a prohibited extra effect alongside a permitted one, and a replacement tested with unchanged consumers. If a concurrent or quantitative promise is selected, freeze its allowed histories or measurement population before generation. E0-D's contract-adequacy exercise remains distinct from conformance scoring; a later clarification creates a new comparison baseline across arms. Runtime safeguards enter the experiment only if their responsibility has been explicitly selected.

**Outputs:** Fresh generation records, behavior and enforcement challenge outcomes, all three coverage views, replayable failing cases, discovered missing context, and owner decisions made using only the contract and evidence. Record when the owner needs implementation code to settle a question; investigate what information was missing from the review surface.

### 9.5 Shared challenge matrix

| Challenge | E1 manifestation | E2 manifestation | Evidence sought |
| --- | --- | --- | --- |
| Missing check | Remove required evidence for one active bootstrap obligation. | Remove the last effective durability check. | Missing required evidence stays visible; known violations reveal lost enforcement. |
| Ineffective assertion | Replace a result assertion with an unconditional success. | Check only that the save handler was called. | Independent violations reveal that the intended promise is unenforced. |
| Omitted result | Drop a failed obligation from aggregation. | Hide the failed restart result. | Accounting detects the omission and prevents apparent success. |
| Stale evidence | Reuse a report after changing contract or checker behavior. | Reuse a report for a changed app artifact. | The result cannot silently represent the changed target. |
| Uncontracted behavior | Add an in-scope surface absent from obligation mappings. | Add an undeclared endpoint or background effect. | Inventory exposes the gap, or reports why that scope cannot be discovered. |
| Broken application behavior | Return a known incorrect evaluation outcome. | Acknowledge a write without persisting it. | The relevant promise fails through its intended observation path. |
| Infrastructure failure | Fail the collector or prevent a required tool from running. | Prevent the evaluator from starting its required fixture environment. | Inability to evaluate stays distinct from a passed check or a meaningful fault detection. |
| Application dependency failure | Simulate a failed dependency where handling is promised. | Deny a write while keeping the evaluator operational. | The application's promised failure response and state effects remain observable and can pass or fail. |
| Valid alternative behavior | Supply a different representation allowed by the agreement. | Change an unspecified internal design while preserving promises. | The evaluator accepts conforming variation and does not overfit an old implementation. |
| Correct tag, wrong meaning | Attach a valid obligation reference to a check of the wrong interpretation. | Check only authenticated access when ownership is required. | Meaning mismatch is exposed despite complete accounting. |
| Shared misunderstanding | Make application and checker agree on the same incorrect interpretation. | Both app and checks allow signed-in Bob to read Alice's record. | Independently fixed expectations reveal false success. |
| Contradictory or unsupported composition | Combine incompatible parent/child conditions or circular assumptions without a grounded guarantee. | Access assumes Records authenticated the caller; Records assumes Access did, while neither does. | The evaluation exposes the unsupported claim or its inability to establish consistency. |
| Changed dependency promise | Change a provider's contract and keep its new local checks green. | Storage acknowledges receipt for later writing while the unchanged system promises durable acknowledgment. | Affected consumer assumptions and system evidence require reevaluation. |
| Required situation never encountered | Register a check but produce no relevant runtime encounters. | Declare failed-write handling but generate only successful writes. | Exercise remains missing; absence of failures is not evidence for the unexercised claim. |
| Seed not meaningfully triggered | Introduce a fault without producing its triggering sequence or observable violation. | Seed loss after restart but never restart with acknowledged records present. | Separate setup or exploration gaps from checker sensitivity. |
| Quiet result after a misleading fix | Stop driving a required condition while leaving reporting green. | Suppress non-owner read attempts instead of fixing authorization. | Independent exercise evidence prevents apparent improvement through weaker exploration. |
| Recovery under stated conditions | Distinguish a witnessed success from a promised bounded recovery claim. | Restore the declared dependencies after faults and assess the agreed pending-operation outcomes. | Recovery assumptions and evidence scope remain explicit. |
| Unestablished caller condition | Treat an unmet local precondition as a pass for an unconditional system promise. | Records and Storage each assume the other validated an invalid request. | Responsibility gaps and public outcomes remain visible; a local exclusion does not discharge the system promise. |
| Extra effect under an agreed policy | Evaluate a permitted and a forbidden effect with the same positive result. | Save correctly while producing an agreed prohibited diagnostic disclosure. | Interpretation uses the selected effect policy and observation scope, not merely successful save output. |
| Unsupported or mismatched evidence | Report a claim established using a method that covers a different boundary or population. | Report request latency using only successful Storage calls when the agreed target covers public requests including failures. | The mismatch or unsupported claim remains visible even if the narrower measurement meets its target. |

The added rows apply only after the corresponding meaning is agreed. Unwanted behavior that still conforms to the selected agreement belongs to the contract-adequacy study, not the known-violation score. Likewise, a missing runtime gate is not a defect unless such a gate was promised.

### 9.6 Measurements and decision rules

Record results per obligation, surface and challenge, with explicit denominators. Useful measurements include false-success and false-rejection counts; fault detection and attribution; inventory omissions; unresolved evaluations; missing-context questions; owner comprehension; review time; and generation and execution cost.

Report meaning-preservation and shared-misunderstanding outcomes separately from assertion mutation and accounting outcomes. Record unresolved interpretations, unsupported composition reasoning, affected evidence after dependency changes, and which trusted inputs made each decision possible. A good aggregate fault score must not hide failure of one of these categories.

For runtime claims, record required-situation encounters and evaluated observations separately from declarations. For seeded challenges, distinguish non-triggered seeds, manifested violations and meaningful detection; record rediscovery frequency and latency for repeated comparable challenges. Report replay success or limits, pending operations, fault and recovery conditions, feedback latency and resource budgets. Longer execution or more encounters alone do not establish stronger semantic coverage.

Assess three objects separately: the application's independently observed conformance, the generated enforcer's interpretation and reporting, and the completeness of the regenerated runnable system. A false success means the enforcer reports a promise met while independent evidence establishes its violation. A false rejection means it reports a violation for behavior independently established as conforming under the same conditions. If independent evaluation cannot decide, record uncertainty rather than forcing the case into either count. Missing infrastructure is an availability or bootstrap problem, not automatically a false report of an application violation.

An inventory gap is not necessarily an application defect. An added surface may be permitted but uncontracted; it becomes a behavioral violation only if the agreed contract forbids it or it breaks another promise. Measure whether the inventory and report expose that distinction.

Record contract-validation findings separately: unsuitable but conforming outcomes, unresolved responsibilities, disputed stakeholder expectations and newly agreed promises. For replacement cases, identify the consumer assumptions and baseline used to judge compatibility. Where operational protection is selected, measure the promised prevention, gate or response separately from detection by the conformance suite. These measures do not establish completeness of the contract or protection outside the assessed scope.

Before running a study, agree on which outcomes invalidate a proposed approach. Candidate invalidating outcomes include a required missing check silently passing, an infrastructure outage being treated as fulfilled evidence, or regeneration weakening a promise without acceptance. A surfaced gap is valuable evidence; it should not be hidden merely to improve a completion rate.

Classify failures as intent or wording problems, insufficient retained context, mistaken enforcement meaning, application defects, inventory limitations or infrastructure failures. Use this classification to revise requirements and select the next experiment. A small finite study can reject weak approaches and compare alternatives; it cannot establish completeness for every future application.

### 9.7 Human validation study

**Question:** Can a technical product owner make appropriate acceptance decisions using the contract and evidence, without implementation inspection?

Prepare review cases with known answers before showing them to the owner. Supply the agreed product brief, contract, scope, evidence and any relevant diagrams. Include a conforming result, a visible violation, missing required evidence, an exception, an unsupported coverage claim, a visible wrong interpretation, and a draft contract that omits a promise explicitly required by the brief. Use the same underlying information when comparing raw YAML with a rendered view.

Include an apparently green runtime result with zero encounters of a required situation, and a post-fix result whose workload stopped producing the old triggering condition. Assess whether the owner requests the missing evidence rather than treating silence as demonstrated correctness.

Use E0-B and E0-D in a separate elicitation round to discover preferences about effects and deletion. Open preferences have no preassigned correct answer. After agreement, prepare review cases that distinguish conformance, missing evidence and suitability under that explicit baseline. Include a correctly reported conforming outcome that exposes an omitted product expectation, and ask whether the agreement needs revision. Do not score the reviewer against an undisclosed expectation or treat a new preference as evidence of an earlier checker failure. If E0-F is selected, also assess whether the reviewer distinguishes a passing test report from demonstrated operational prevention.

Ask the owner to accept the stated claim, identify a violation, or request clarification or further evidence, and to identify the material supporting the decision. Score the decision against the case's conditions, including justified deferral. Record false acceptance, false rejection, missed gaps, reasons, confidence and time. Predeclare which errors invalidate an approach before the study; avoiding code inspection alone is not a successful outcome.

Only score distinctions available from the supplied materials. A hidden application violation accompanied by falsely convincing evidence is a checker or evidence-pipeline failure, not an error the owner can be expected to infer without a clue. The shared-misunderstanding challenges assess that separate failure mode. This distinction prevents a comprehension study from being mistaken for proof that evidence is truthful.

Where practical, blind reviewers to the generation arm. Avoid testing the same person repeatedly on an already revealed fault, or report that learning effect. A small owner study can identify review problems; it cannot establish usability for every future reviewer. Keep its acceptance-decision measures separate from Q4's study of subjective application-quality obligations.

## 10. Research sequence and remaining decisions

### 10.1 Decisions to explore with the owner

| Decision | What needs agreement for the first worked example | What can remain open |
| --- | --- | --- |
| Meaning and acceptance basis | The interpretation of each example promise, what observations count, and whether the owner agrees to its proposed evaluation account. | The general contract language and universal evidence policy. |
| Exercise and ongoing confidence | The required semantic situations, fault and recovery conditions, and what evidence is needed after a fix or regeneration in the first study. | A universal encounter threshold, testing schedule, replay backend or runtime method for all obligations. |
| Regeneration freedom and retained inputs | Which example outcomes and design constraints are fixed, and the allowed input manifest for each compared arm. | A single mandatory retained-bundle format and every future project's design policy. |
| Contract boundaries | How the example's logical scopes map to its observable responsibilities and dependency assumptions. | Whether all projects must preserve those boundaries as actual implementation modules. |
| Responsibilities and effect policy | For selected E0-A/B cases, who establishes each condition, which effects are constrained, and which remain open. | A universal default for unmentioned behavior or a complete effect vocabulary. |
| Replacement and product suitability | For selected E0-C/D cases, what consumers may rely on and which outcomes the owner actually wants, including unresolved tradeoffs. | Exact equivalence for every regeneration and one mandatory stakeholder-review process. |
| Claim kinds and support | Which E0-E cases enter the first study, with their observation boundaries and evidence criteria. | Support for every application domain or one method for all claims. |
| Operational responsibility | Whether any E0-F protection is part of the selected study and what it promises. | Mandatory runtime enforcement, deployment gates or incident-response automation. |

These are preference and authority decisions; a tool survey cannot settle them. Record a local experimental choice as local, rather than silently promoting it to a system-wide requirement.

The owner need not resolve every case to begin. Choose a small coherent baseline, mark the other cases open, and revisit them when their answers could change the language or evidence model. The central language question is which meanings Obligated guarantees across projects and which project-specific interpretations it merely records.

### 10.2 Prioritized investigations

| Priority | Investigation | Evidence needed before expanding it |
| --- | --- | --- |
| First | Work through a selected E0 subset with the owner, including the YAML and rendered review sketches. | Agreed meanings, responsibility and effect boundaries, explicit unknowns, candidate acceptance observations and regeneration-input manifests. |
| First | Apply contract responsibilities, frame conditions, behavioral substitution and requirements validation to E0-A through E0-D. | Concrete distinctions between violated promises, unsupported assumptions, permitted variation and inadequate agreements; no adoption of the source languages or processes. |
| First | Study FRET's interpretation explanations and AGREE's assumption/guarantee composition through small examples. | Concrete lessons for detecting wrong meanings, unsupported assumptions and contradictory promises; no tooling adoption is required. |
| First | Apply the Antithesis distinctions to E0's coverage and known-violation examples. | Separate declared checks, meaningful encounters, held properties and detected violations, with fault assumptions and replay limits stated. |
| Next | Run a bounded E1 slice, starting with enough machinery to exercise the essential meaning, accounting and trust challenges. | Application, checker and reporting outcomes assessed separately, including a shared-error case. Expand to contrasting languages to test portability once the initial protocol is interpretable. |
| Next | Run E2 for the agreed stateful example and one partial-regeneration dependency change. | System evidence that local green results cannot substitute for, plus identified affected consumers and assumptions. |
| Alongside | Run the human validation study, first on E0 review material and then on generated results. | Observable acceptance decisions, missed gaps and evidence requests; reviewer comprehension is separate from truthfulness of the evidence pipeline. |
| Alongside | Use E0-E/F to test proposed language meanings against different claim kinds and operational responsibilities. | An explicit supported scope, differences in evidence meaning and owner decisions about protection; additional prototypes only when justified by these findings. |
| Later | Compare distribution and specify a first supported system. | A bounded account of what the experiments establish, failed approaches, remaining trust and chosen compatibility limits. |

Do not turn the entire question list into prerequisites for the first study. Keep YAML as a leading authoring candidate while testing whether its contents preserve meaning. Defer final namespace spelling, a complete schema, packaging and exhaustive application-domain support.

When an approach produces false success on a required challenge, identify the cause and revise or reject that approach before increasing its complexity. When evidence is inconclusive, retain that result. The next specification should state its supported claims and limits from these findings rather than from the length or completeness of the discovery narrative.

## 11. Document completeness and evidence status

- [x] Record confirmed requirements and decisions deliberately left open.
- [x] Separate those decisions from proposed requirements and working assumptions.
- [x] Compare relevant approaches using primary-source links and bounded claims.
- [x] Give each candidate bootstrap obligation a purpose, observable acceptance criteria and a counterexample.
- [x] Explain the separate coverage views and their discovery limits.
- [x] Investigate the contract lifecycle without selecting its commands or schemas.
- [x] Give each major open question alternatives, tradeoffs and a concrete investigation.
- [x] Add a worked paper example linking intent, nested promises, observations, review and regeneration.
- [x] Design both regeneration experiments, including meaning preservation, shared misunderstandings and composition failures.
- [x] Distinguish regenerated enforcement arms from the preserved-checker comparison control.
- [x] Define a human validation study with observable acceptance decisions.
- [x] Incorporate Antithesis research into meaningful exercise, challenge outcomes and maintaining confidence after changes.
- [x] Add source-backed investigations of contract responsibilities, permitted effects, replacement compatibility and adequacy of the agreement itself.
- [x] Extend E0 with open cases spanning concurrency, recovery, statistical evidence, privacy and human assessment.
- [x] Distinguish conformance evaluation from deployment gates, runtime prevention and detection after an event, without requiring operational tooling.
- [x] Separate owner decisions, targeted research and deferred design choices.
- [x] Preserve the distinction between proposed experiments and completed demonstrations.

| Item | Current evidence status |
| --- | --- |
| Existing approaches | Primary-source documentation reviewed; behavior not independently audited here. |
| FRET and AGREE | Primary overviews reviewed; the targeted interpretation and composition comparisons remain to be done. |
| Antithesis | Articles and documentation reviewed; coverage and maintenance implications are proposals, not adopted platform requirements or independently replicated results. |
| Foundational contract research | Primary material on Design by Contract, frame conditions, behavioral substitution and requirements validation reviewed; the proposed adaptations to Obligated remain unvalidated. |
| E0 worked example | Candidate promises and six extended paper investigations written; all new choices remain open. Owner agreement, completed walkthroughs and review sketches remain outstanding. |
| E1 and E2 | Experimental designs only; no generation trials or conformance results. |
| Human validation | Study design only; no observed owner acceptance results. |
| System specification | Deferred pending bounded findings and explicit owner decisions. |

The checked items concern this document's content. They do not establish that Obligated's proposed system obligations have been implemented or satisfied.
