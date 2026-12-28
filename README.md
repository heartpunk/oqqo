# OQQO

Relate two representations of state. A guarded AYXG adapter presents a
partial reading. The implementation provides two operations on that reading.

* Populate an output valuation from a concrete input accepted by the guard.
* Ask a question about the output as a predicate on the input, retaining the guard.

`Oqqo.preimage_populate` proves that these agree for every input and Boolean
question. In Python use AYXG's `eval_adapter` and OQQO's `preimage`.
The Lean proof is about the Lean definitions. It does not verify the Python evaluator.

A reverse reading, if available, is another adapter. Predicate transport works
even when a reverse reading cannot recover information. UFDA's RV64 example
reconstructs the raw observed values, leaving all unobserved host state alone.
Nothing here chooses when to stop execution or requires paired transitions.
The general FSOA mapping and losslessness definitions have not moved.
