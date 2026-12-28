"""State correspondence via AYXG guarded adapters. No execution boundaries here."""
from collections.abc import Mapping

from ayxg.expr import TypedExpr
from ayxg.qfabv import (
    BoolSort, QFAbvAdapter, QFAbvContext, QFAbvExpr, QFAbvUpdate, decode_sort,
)


def by_name(source: QFAbvContext, target: QFAbvContext, guard: TypedExpr,
            readings: Mapping[str, TypedExpr]) -> QFAbvAdapter:
    """Assemble an AYXG adapter in target order without shadowing or defaults."""
    for context in (source, target):
        names = [d.name for d in context.declarations]
        if len(set(names)) != len(names):
            raise ValueError("ambiguous named context")
    if set(names) != set(readings):
        raise ValueError(f"unmatched readings: {set(names) ^ set(readings)}")
    rhs = tuple(source.expression(readings[d.name], decode_sort(d.sort))
                for d in target.declarations)
    return QFAbvAdapter(source.expression(guard, BoolSort()), QFAbvUpdate(source, target, rhs))


def preimage(adapter: QFAbvAdapter, question: QFAbvExpr) -> QFAbvExpr:
    """Oqqo.preimage. Keep the guard even for a constant question."""
    node = TypedExpr.conjoin(adapter.guard.node, question.substitute(adapter.update).node)
    return adapter.update.source.expression(node, BoolSort())
