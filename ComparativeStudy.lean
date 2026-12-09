import ResponsibilityOS.AssuranceEvolution
import AssuranceEconomics
import Lean

/-!
# A common update path for compressed, local and accountable assurance

This module instantiates the published numerical/support/receipt interfaces.
It checks the same origin, the old packet, and the current local views before
using an actual compressed calculation on the changed physical branch.
The conclusions concern the declared models and complete supplied lineage.
They do not assert independent discovery, optimal cost, or external authenticity.
-/

namespace BeaconJoint

open ResponsibilityOS
open ResponsibilityOS.AssuranceEvolution
open ResponsibilityOS.AssuranceEvolution.Integration

def refreshPhysicalCompressed (previous : Packet) (current : Snapshot) : LocalCertificate :=
  if (previous.local .physical).source = view current .physical then
    previous.local .physical
  else Compressed.computePhysicalCompressed (view current .physical)

def refreshCompressed (previous : Packet) (current : Snapshot) : Packet :=
  ⟨current, refreshPhysicalCompressed previous current,
    reuseLocal previous current .ai, reuseLocal previous current .cyber⟩

theorem physical_refresh_equals_reuse (previous : Packet) (current : Snapshot) :
    refreshPhysicalCompressed previous current = reuseLocal previous current .physical := by
  simp only [refreshPhysicalCompressed, reuseLocal,
    Compressed.compressed_local_equals_full, issueLocal]

theorem compressed_refresh_equals_full (old current : Snapshot) (previous : Packet)
    (verified : verify old previous = true) : refreshCompressed previous current = issue current := by
  have same : refreshCompressed previous current = refreshed previous current := by
    simp only [refreshCompressed, refreshed, physical_refresh_equals_reuse]
  rw [same]
  exact refresh_equals_full old current previous verified

/-- Ordinary updates remain within one declared judgment origin.
    A root change or unverified cache is rejected at this entry point. -/
def prepare (root : Anchor) (old current : Snapshot) (previous : Packet) : Option Packet :=
  if old.anchor = root ∧ current.anchor = root ∧ verify old previous = true then
    some (refreshCompressed previous current)
  else none

theorem prepare_issued (root : Anchor) (old current : Snapshot)
    (oldRoot : old.anchor = root) (currentRoot : current.anchor = root) :
    prepare root old current (issue old) = some (issue current) := by
  have checked : verify old (issue old) = true := by simp [verify]
  simp only [prepare, oldRoot, currentRoot, checked, and_self, ↓reduceIte]
  rw [compressed_refresh_equals_full old current (issue old) checked]

theorem prepare_correct (root : Anchor) (old current : Snapshot) (previous packet : Packet)
    (accepted : prepare root old current previous = some packet) :
    old.anchor = root ∧ current.anchor = root ∧ verify old previous = true ∧
      packet = issue current := by
  unfold prepare at accepted
  split at accepted
  · rename_i checked
    refine ⟨checked.1, checked.2.1, checked.2.2, ?_⟩
    have equal : refreshCompressed previous current = packet := Option.some.inj accepted
    exact equal.symm.trans (compressed_refresh_equals_full old current previous checked.2.2)
  · simp at accepted

theorem root_change_rejected (root : Anchor) (old current : Snapshot) (previous : Packet)
    (changed : current.anchor ≠ root) : prepare root old current previous = none := by
  simp [prepare, changed]

theorem invalid_old_packet_rejected (root : Anchor) (old current : Snapshot) (previous : Packet)
    (invalid : verify old previous = false) : prepare root old current previous = none := by
  simp [prepare, invalid]

theorem prepared_local_preservation (root : Anchor) (old current : Snapshot)
    (previous packet : Packet) (accepted : prepare root old current previous = some packet)
    (d : Domain) (sameView : view old d = view current d) :
    packet.local d = previous.local d := by
  obtain ⟨_, _, checked, exactPacket⟩ := prepare_correct root old current previous packet accepted
  rw [exactPacket, verified_exact checked, issued_local, issued_local]
  exact (local_projection_suffices old current d sameView).symm

theorem prepared_domain_sound (root : Anchor) (old current : Snapshot)
    (previous packet : Packet) (accepted : prepare root old current previous = some packet)
    (d : Domain) (w : World d) (premises : Premises current d w) :
    ((packet.local d).review = some .nonApplicable → score current d w ≤ (context current d).threshold) ∧
    ((packet.local d).review = some .required → (context current d).threshold < score current d w) := by
  have exactPacket := (prepare_correct root old current previous packet accepted).2.2.2
  rw [exactPacket, issued_local]
  exact issued_decision_sound current d w premises

theorem prepared_models_nonempty (root : Anchor) (old current : Snapshot)
    (previous packet : Packet) (accepted : prepare root old current previous = some packet)
    (d : Domain) (available : (packet.local d).review.isSome = true) :
    ∃ w : World d, Premises current d w := by
  have exactPacket := (prepare_correct root old current previous packet accepted).2.2.2
  rw [exactPacket, issued_local] at available
  exact issued_nonempty current d available

theorem prepared_receipt_exact (root : Anchor) (old current : Snapshot)
    (previous packet : Packet) (accepted : prepare root old current previous = some packet)
    (credentials : List Credential) (epoch : Lineage.Epoch) (boundary : Lineage.Boundary) :
    receive current packet credentials epoch boundary =
      receive current (issue current) credentials epoch boundary := by
  rw [(prepare_correct root old current previous packet accepted).2.2.2]

/-- A single prepared packet supports all three numerical meanings, local
    preservation and the already specified receipt result. No separate
    numerical cache is substituted at the responsibility boundary. -/
theorem same_preparation_preserves_joint_contract (root : Anchor) (old current : Snapshot)
    (previous packet : Packet) (accepted : prepare root old current previous = some packet)
    (credentials : List Credential) (epoch : Lineage.Epoch) (boundary : Lineage.Boundary) :
    current.anchor = root ∧ packet = issue current ∧
    (∀ d, view old d = view current d → packet.local d = previous.local d) ∧
    (∀ d (w : World d), Premises current d w →
      ((packet.local d).review = some .nonApplicable → score current d w ≤ (context current d).threshold) ∧
      ((packet.local d).review = some .required → (context current d).threshold < score current d w)) ∧
    receive current packet credentials epoch boundary =
      receive current (issue current) credentials epoch boundary := by
  have checked := prepare_correct root old current previous packet accepted
  exact ⟨checked.2.1, checked.2.2.2,
    fun d h => prepared_local_preservation root old current previous packet accepted d h,
    fun d w h => prepared_domain_sound root old current previous packet accepted d w h,
    prepared_receipt_exact root old current previous packet accepted credentials epoch boundary⟩

/-- Old and newly generated duties are connected to this same prepared packet.
    The complete starting epoch and authorized history are explicit inputs. -/
theorem prepared_history_preserves_sources (root : Anchor) (old current : Snapshot)
    (previous packet : Packet) (prepared : prepare root old current previous = some packet)
    (credentials : List Credential) (epoch last : Lineage.Epoch) (boundary : Lineage.Boundary)
    (result : Bool) (received : receive current packet credentials epoch boundary = some result)
    (same : epoch.generation = current.scope.generation) (policy : Lineage.Policy)
    (history : Lineage.History policy (enroll current epoch same) last) :
    current.anchor = root ∧
    (∀ duty ∈ epoch.duties, ∃ endpoint,
      Lineage.Follows history (.openDuty duty) endpoint ∧ Lineage.Sound policy last endpoint) ∧
    (∀ d, (packet.local d).review ≠ some .nonApplicable → ∃ endpoint,
      Lineage.Follows history (.openDuty (reviewDuty current d)) endpoint ∧ Lineage.Sound policy last endpoint) := by
  have origin := (prepare_correct root old current previous packet prepared).2.1
  exact ⟨origin, received_history_preserves_sources current packet credentials epoch last
    boundary result received same policy history⟩

theorem fixture_preparation_nonempty :
    prepare Fixture.anchor (Fixture.snapshot true) (Fixture.snapshot false)
      (issue (Fixture.snapshot true)) = some (issue (Fixture.snapshot false)) := by
  exact prepare_issued _ _ _ rfl rfl

theorem fixture_locality_and_restoration :
    issueLocal (Fixture.snapshot true) .physical = issueLocal (Fixture.snapshot false) .physical ∧
    issueLocal (Fixture.snapshot true) .ai = issueLocal (Fixture.snapshot false) .ai ∧
    prepare Fixture.anchor (Fixture.snapshot false) (Fixture.snapshot true)
      (issue (Fixture.snapshot false)) = some (issue (Fixture.snapshot true)) := by
  refine ⟨?_, ?_, prepare_issued _ _ _ rfl rfl⟩ <;> decide

end BeaconJoint

/-!
## Dependencies generated from the actual issuer on a finite catalogue

The catalogue below is an explicit finite input, not a claim that arbitrary
evidence records have been reduced to a complete finite abstraction.  The
checker compares the actual upstream issuer's lower bound, upper bound and
review, under equal local contexts.  It searches subsets of the issuer's
declared evidence tags.  A successful search is sufficient on this catalogue;
no unique-minimum or performance claim is made.

At update time catalogue membership, equal context and equal selected
observations are checked.  Reused numerical data is attached to the complete
current View.  Every other case uses the proved exact compressed issuer.  A
verified old packet and unchanged judgment origin are required at the public
entry point.  Both paths are proved equal to the same existing issue, receive
and responsibility-history interfaces.
-/

namespace BeaconComparative2026

open ResponsibilityOS
open ResponsibilityOS.AssuranceEvolution
open ResponsibilityOS.AssuranceEvolution.Integration

/-- Every output that can change numerical certification or review work. -/
structure NumericPayload where
  lower : Int
  upper : Int
  review : Option BeaconEvidence.Review
  deriving DecidableEq, Repr

def numericPayload (certificate : LocalCertificate) : NumericPayload :=
  ⟨certificate.lower, certificate.upper, certificate.review⟩

def issuedPayload (s : Snapshot) (d : Domain) : NumericPayload :=
  numericPayload (issueLocal s d)

def evidenceProjection (s : Snapshot) (d : Domain) (tags : List String) : List Bool :=
  tags.map (fun tag => present (view s d) tag)

/-- Complete pairwise checking on the supplied catalogue, with context fixed.
    This includes unavailable, hold and required outputs as well as success. -/
def dependencyCheck (catalogue : List Snapshot) (d : Domain) (tags : List String) : Bool :=
  catalogue.all (fun old => catalogue.all (fun current =>
    decide (context old d = context current d →
      evidenceProjection old d tags = evidenceProjection current d tags →
      issuedPayload old d = issuedPayload current d)))

theorem dependencyCheck_sound (catalogue : List Snapshot) (d : Domain) (tags : List String)
    (checked : dependencyCheck catalogue d tags = true)
    (old current : Snapshot) (oldIn : old ∈ catalogue) (currentIn : current ∈ catalogue)
    (sameContext : context old d = context current d)
    (sameProjection : evidenceProjection old d tags = evidenceProjection current d tags) :
    issuedPayload old d = issuedPayload current d := by
  have pairs : ∀ a ∈ catalogue, ∀ b ∈ catalogue,
      context a d = context b d →
      evidenceProjection a d tags = evidenceProjection b d tags →
      issuedPayload a d = issuedPayload b d := by
    simpa only [dependencyCheck, List.all_eq_true, decide_eq_true_eq] using checked
  exact pairs old oldIn current currentIn sameContext sameProjection

def dependencyCandidates : List String → List (List String)
  | [] => [[]]
  | tag :: tags =>
    let rest := dependencyCandidates tags
    rest ++ rest.map (tag :: ·)

/-- An executable, finite search. `none` is an ordinary fallback outcome. -/
def compileDependency (catalogue : List Snapshot) (d : Domain) : Option (List String) :=
  (dependencyCandidates (dependencies d)).find? (dependencyCheck catalogue d)

theorem compiled_dependency_sound (catalogue : List Snapshot) (d : Domain) (tags : List String)
    (compiled : compileDependency catalogue d = some tags)
    (old current : Snapshot) (oldIn : old ∈ catalogue) (currentIn : current ∈ catalogue)
    (sameContext : context old d = context current d)
    (sameProjection : evidenceProjection old d tags = evidenceProjection current d tags) :
    issuedPayload old d = issuedPayload current d := by
  have checked : dependencyCheck catalogue d tags = true := List.find?_some compiled
  exact dependencyCheck_sound catalogue d tags checked old current
    oldIn currentIn sameContext sameProjection

/-- The entire source View is current even when numerical data is reused. -/
def rebindPayload (current : Snapshot) (d : Domain) (data : NumericPayload) : LocalCertificate :=
  ⟨d, view current d, data.lower, data.upper, data.review⟩

theorem rebind_issuedPayload (current : Snapshot) (d : Domain) :
    rebindPayload current d (issuedPayload current d) = issueLocal current d := by
  rfl

def fallbackLocal (current : Snapshot) : Domain → LocalCertificate
  | .physical => Compressed.computePhysicalCompressed (view current .physical)
  | .ai => issueLocal current .ai
  | .cyber => issueLocal current .cyber

theorem fallbackLocal_equals_full (current : Snapshot) (d : Domain) :
    fallbackLocal current d = issueLocal current d := by
  cases d <;> simp only [fallbackLocal, Compressed.compressed_local_equals_full, issueLocal]

def reuseConditions (catalogue : List Snapshot) (old current : Snapshot)
    (d : Domain) (tags : List String) : Prop :=
  old ∈ catalogue ∧ current ∈ catalogue ∧
  context old d = context current d ∧
  evidenceProjection old d tags = evidenceProjection current d tags

instance (catalogue : List Snapshot) (old current : Snapshot) (d : Domain) (tags : List String) :
    Decidable (reuseConditions catalogue old current d tags) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

def refreshLocalDerived (catalogue : List Snapshot) (old current : Snapshot)
    (previous : Packet) (d : Domain) : LocalCertificate :=
  match compileDependency catalogue d with
  | none => fallbackLocal current d
  | some tags =>
    if reuseConditions catalogue old current d tags then
      rebindPayload current d (numericPayload (previous.local d))
    else fallbackLocal current d

theorem refreshLocalDerived_reuses (catalogue : List Snapshot) (old current : Snapshot)
    (previous : Packet) (d : Domain) (tags : List String)
    (compiled : compileDependency catalogue d = some tags)
    (eligible : reuseConditions catalogue old current d tags) :
    refreshLocalDerived catalogue old current previous d =
      rebindPayload current d (numericPayload (previous.local d)) := by
  simp only [refreshLocalDerived, compiled, eligible, ↓reduceIte]

theorem refreshLocalDerived_equals_full (catalogue : List Snapshot) (old current : Snapshot)
    (previous : Packet) (verified : verify old previous = true) (d : Domain) :
    refreshLocalDerived catalogue old current previous d = issueLocal current d := by
  unfold refreshLocalDerived
  split
  · exact fallbackLocal_equals_full current d
  · rename_i tags compiled
    split
    · rename_i eligible
      have same := compiled_dependency_sound catalogue d tags compiled old current
        eligible.1 eligible.2.1 eligible.2.2.1 eligible.2.2.2
      rw [verified_exact verified, issued_local]
      change rebindPayload current d (issuedPayload old d) = issueLocal current d
      rw [same]
      exact rebind_issuedPayload current d
    · exact fallbackLocal_equals_full current d

/-- Unlisted states always use the exact full-result fallback. -/
theorem unlisted_current_uses_fallback (catalogue : List Snapshot) (old current : Snapshot)
    (previous : Packet) (d : Domain) (outside : current ∉ catalogue) :
    refreshLocalDerived catalogue old current previous d = fallbackLocal current d := by
  unfold refreshLocalDerived
  split
  · rfl
  · simp [reuseConditions, outside]

theorem context_change_uses_fallback (catalogue : List Snapshot) (old current : Snapshot)
    (previous : Packet) (d : Domain) (changed : context old d ≠ context current d) :
    refreshLocalDerived catalogue old current previous d = fallbackLocal current d := by
  unfold refreshLocalDerived
  split
  · rfl
  · simp [reuseConditions, changed]

def refreshDerived (catalogue : List Snapshot) (old current : Snapshot) (previous : Packet) : Packet :=
  ⟨current, refreshLocalDerived catalogue old current previous .physical,
    refreshLocalDerived catalogue old current previous .ai,
    refreshLocalDerived catalogue old current previous .cyber⟩

theorem refreshDerived_equals_full (catalogue : List Snapshot) (old current : Snapshot)
    (previous : Packet) (verified : verify old previous = true) :
    refreshDerived catalogue old current previous = issue current := by
  simp only [refreshDerived, issue,
    refreshLocalDerived_equals_full catalogue old current previous verified]

def prepareDerived (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous : Packet) : Option Packet :=
  if old.anchor = root ∧ current.anchor = root ∧ verify old previous = true then
    some (refreshDerived catalogue old current previous)
  else none

theorem prepareDerived_issued (root : Anchor) (catalogue : List Snapshot) (old current : Snapshot)
    (oldRoot : old.anchor = root) (currentRoot : current.anchor = root) :
    prepareDerived root catalogue old current (issue old) = some (issue current) := by
  have checked : verify old (issue old) = true := by simp [verify]
  simp only [prepareDerived, oldRoot, currentRoot, checked, and_self, ↓reduceIte]
  rw [refreshDerived_equals_full catalogue old current (issue old) checked]

theorem prepareDerived_correct (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous packet : Packet)
    (accepted : prepareDerived root catalogue old current previous = some packet) :
    old.anchor = root ∧ current.anchor = root ∧ verify old previous = true ∧
      packet = issue current := by
  unfold prepareDerived at accepted
  split at accepted
  · rename_i checked
    refine ⟨checked.1, checked.2.1, checked.2.2, ?_⟩
    have equal : refreshDerived catalogue old current previous = packet := Option.some.inj accepted
    exact equal.symm.trans (refreshDerived_equals_full catalogue old current previous checked.2.2)
  · simp at accepted

theorem derived_root_change_rejected (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous : Packet) (changed : current.anchor ≠ root) :
    prepareDerived root catalogue old current previous = none := by
  simp [prepareDerived, changed]

theorem derived_invalid_old_packet_rejected (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous : Packet) (invalid : verify old previous = false) :
    prepareDerived root catalogue old current previous = none := by
  simp [prepareDerived, invalid]

theorem preparedDerived_currentView (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous packet : Packet)
    (accepted : prepareDerived root catalogue old current previous = some packet) (d : Domain) :
    (packet.local d).source = view current d := by
  rw [(prepareDerived_correct root catalogue old current previous packet accepted).2.2.2,
    issued_local]
  rfl

theorem preparedDerived_payload_preservation (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous packet : Packet)
    (accepted : prepareDerived root catalogue old current previous = some packet)
    (d : Domain) (tags : List String) (compiled : compileDependency catalogue d = some tags)
    (eligible : reuseConditions catalogue old current d tags) :
    numericPayload (packet.local d) = numericPayload (previous.local d) := by
  obtain ⟨_, _, checked, exactPacket⟩ :=
    prepareDerived_correct root catalogue old current previous packet accepted
  rw [exactPacket, verified_exact checked, issued_local, issued_local]
  exact (compiled_dependency_sound catalogue d tags compiled old current
    eligible.1 eligible.2.1 eligible.2.2.1 eligible.2.2.2).symm

theorem preparedDerived_local_preservation (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous packet : Packet)
    (accepted : prepareDerived root catalogue old current previous = some packet)
    (d : Domain) (sameView : view old d = view current d) :
    packet.local d = previous.local d := by
  obtain ⟨_, _, checked, exactPacket⟩ :=
    prepareDerived_correct root catalogue old current previous packet accepted
  rw [exactPacket, verified_exact checked, issued_local, issued_local]
  exact (local_projection_suffices old current d sameView).symm

theorem preparedDerived_domain_sound (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous packet : Packet)
    (accepted : prepareDerived root catalogue old current previous = some packet)
    (d : Domain) (w : World d) (premises : Premises current d w) :
    ((packet.local d).review = some .nonApplicable → score current d w ≤ (context current d).threshold) ∧
    ((packet.local d).review = some .required → (context current d).threshold < score current d w) := by
  rw [(prepareDerived_correct root catalogue old current previous packet accepted).2.2.2,
    issued_local]
  exact issued_decision_sound current d w premises

theorem preparedDerived_models_nonempty (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous packet : Packet)
    (accepted : prepareDerived root catalogue old current previous = some packet)
    (d : Domain) (available : (packet.local d).review.isSome = true) :
    ∃ w : World d, Premises current d w := by
  rw [(prepareDerived_correct root catalogue old current previous packet accepted).2.2.2,
    issued_local] at available
  exact issued_nonempty current d available

theorem preparedDerived_receipt_exact (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous packet : Packet)
    (accepted : prepareDerived root catalogue old current previous = some packet)
    (credentials : List Credential) (epoch : Lineage.Epoch) (boundary : Lineage.Boundary) :
    receive current packet credentials epoch boundary =
      receive current (issue current) credentials epoch boundary := by
  rw [(prepareDerived_correct root catalogue old current previous packet accepted).2.2.2]

/-- Generated dependency reuse, complete current provenance, domain semantics
    and the existing receiver all concern this one prepared packet. -/
theorem same_derived_preparation_preserves_joint_contract
    (root : Anchor) (catalogue : List Snapshot) (old current : Snapshot)
    (previous packet : Packet)
    (accepted : prepareDerived root catalogue old current previous = some packet)
    (credentials : List Credential) (epoch : Lineage.Epoch) (boundary : Lineage.Boundary) :
    current.anchor = root ∧ packet = issue current ∧
    (∀ d, (packet.local d).source = view current d) ∧
    (∀ d tags, compileDependency catalogue d = some tags →
      reuseConditions catalogue old current d tags →
      numericPayload (packet.local d) = numericPayload (previous.local d)) ∧
    (∀ d (w : World d), Premises current d w →
      ((packet.local d).review = some .nonApplicable → score current d w ≤ (context current d).threshold) ∧
      ((packet.local d).review = some .required → (context current d).threshold < score current d w)) ∧
    receive current packet credentials epoch boundary =
      receive current (issue current) credentials epoch boundary := by
  have checked := prepareDerived_correct root catalogue old current previous packet accepted
  exact ⟨checked.2.1, checked.2.2.2,
    fun d => preparedDerived_currentView root catalogue old current previous packet accepted d,
    fun d tags generated eligible => preparedDerived_payload_preservation root catalogue old current
      previous packet accepted d tags generated eligible,
    fun d w h => preparedDerived_domain_sound root catalogue old current previous packet accepted d w h,
    preparedDerived_receipt_exact root catalogue old current previous packet accepted
      credentials epoch boundary⟩

/-- The same receiver result connects old and newly generated duties to the
    supplied authorized history, including surviving or discharged endpoints. -/
theorem preparedDerived_history_preserves_sources (root : Anchor) (catalogue : List Snapshot)
    (old current : Snapshot) (previous packet : Packet)
    (prepared : prepareDerived root catalogue old current previous = some packet)
    (credentials : List Credential) (epoch last : Lineage.Epoch) (boundary : Lineage.Boundary)
    (result : Bool) (received : receive current packet credentials epoch boundary = some result)
    (same : epoch.generation = current.scope.generation) (policy : Lineage.Policy)
    (history : Lineage.History policy (enroll current epoch same) last) :
    current.anchor = root ∧
    (∀ duty ∈ epoch.duties, ∃ endpoint,
      Lineage.Follows history (.openDuty duty) endpoint ∧ Lineage.Sound policy last endpoint) ∧
    (∀ d, (packet.local d).review ≠ some .nonApplicable → ∃ endpoint,
      Lineage.Follows history (.openDuty (reviewDuty current d)) endpoint ∧ Lineage.Sound policy last endpoint) := by
  have origin := (prepareDerived_correct root catalogue old current previous packet prepared).2.1
  exact ⟨origin, received_history_preserves_sources current packet credentials epoch last
    boundary result received same policy history⟩

namespace CatalogueFixture

/-- This finite input includes withdrawal/restoration of sandbox evidence and
    a source-record identifier change that leaves the numerical payload alone. -/
def renamed : Snapshot :=
  { Fixture.snapshot true with evidence :=
    (Fixture.snapshot true).evidence.map (fun e => { e with id := e.id ++ "-renewed" }) }

def catalogue : List Snapshot := [Fixture.snapshot true, Fixture.snapshot false, renamed]

theorem generated_dependencies :
    compileDependency catalogue .physical = some [] ∧
    compileDependency catalogue .ai = some [] ∧
    compileDependency catalogue .cyber = some ["sandbox"] := by
  decide

theorem generated_reuse_with_current_source :
    view (Fixture.snapshot true) .physical ≠ view renamed .physical ∧
    refreshLocalDerived catalogue (Fixture.snapshot true) renamed
        (issue (Fixture.snapshot true)) .physical =
      rebindPayload renamed .physical (issuedPayload (Fixture.snapshot true) .physical) ∧
    (refreshLocalDerived catalogue (Fixture.snapshot true) renamed
      (issue (Fixture.snapshot true)) .physical).source = view renamed .physical := by
  refine ⟨by decide, ?_, ?_⟩
  · exact refreshLocalDerived_reuses _ _ _ _ _ [] generated_dependencies.1 (by decide)
  · rw [refreshLocalDerived_equals_full catalogue _ _ _ (by simp [verify])]
    rfl

theorem withdrawal_and_restoration :
    prepareDerived Fixture.anchor catalogue (Fixture.snapshot true) (Fixture.snapshot false)
      (issue (Fixture.snapshot true)) = some (issue (Fixture.snapshot false)) ∧
    prepareDerived Fixture.anchor catalogue (Fixture.snapshot false) (Fixture.snapshot true)
      (issue (Fixture.snapshot false)) = some (issue (Fixture.snapshot true)) := by
  exact ⟨prepareDerived_issued _ _ _ _ rfl rfl, prepareDerived_issued _ _ _ _ rfl rfl⟩

end CatalogueFixture
end BeaconComparative2026

#print axioms BeaconJoint.compressed_refresh_equals_full
#print axioms BeaconJoint.prepare_correct
#print axioms BeaconJoint.same_preparation_preserves_joint_contract
#print axioms BeaconJoint.prepared_history_preserves_sources
#print axioms BeaconComparative2026.compiled_dependency_sound
#print axioms BeaconComparative2026.refreshDerived_equals_full
#print axioms BeaconComparative2026.prepareDerived_correct
#print axioms BeaconComparative2026.same_derived_preparation_preserves_joint_contract
#print axioms BeaconComparative2026.preparedDerived_history_preserves_sources
#print axioms BeaconComparative2026.CatalogueFixture.generated_reuse_with_current_source
