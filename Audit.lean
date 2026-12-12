import Statement
import LyndonUllman

-- Each proof must have the exact type specified independently in Statement.lean.
theorem Audit.kimKoberda : Statement.kimKoberda := LU.kim_koberda
theorem Audit.rational : Statement.rational := LU.lyndon_ullman_matrices
theorem Audit.kernel : Statement.kernel := LU.lyndon_ullman_explicit

#check LU.kim_koberda
#check LU.lyndon_ullman_matrices
#check LU.lyndon_ullman_explicit
#print LU.generatorsQ
#print LU.representationQ
#check LU.representationQ_lower
#check LU.representationQ_upper
#check LU.lyndon_ullman_kernel
#check LU.lyndon_ullman_relation
#check LU.lyndon_ullman
#check LU.lyndon_ullman_not_free
#check LU.lyndon_ullman_real

#print axioms LU.representationQ_lower
#print axioms LU.representationQ_upper
#print axioms LU.representationQ_range_eq_closure
#print axioms LU.integer_table
#print axioms LU.initial_table
#print axioms LU.boxes
#print axioms LU.quot_den
#print axioms LU.quot_fiber_card
#print axioms LU.select_many
#print axioms LU.table_step
#print axioms LU.table_cap
#print axioms LU.numeric_impossible
#print axioms LU.positive_relation
#print axioms LU.FreeSeparation.hopfian
#print axioms LU.lyndon_ullman_relation
#print axioms LU.lyndon_ullman_kernel
#print axioms LU.lyndon_ullman
#print axioms LU.lyndon_ullman_real
#print axioms LU.lyndon_ullman_not_free
#print axioms LU.lyndon_ullman_explicit
#print axioms LU.lyndon_ullman_matrices
#print axioms LU.kim_koberda
#print axioms Audit.kimKoberda
#print axioms Audit.rational
#print axioms Audit.kernel
