import unittest
from itertools import product

from ayxg import (
    BoolSort,
    Declaration,
    QFAbvContext,
    QFAbvValuation,
    TypedExpr,
    eval_adapter,
    eval_expr,
)
from ayxg.expr import BOOL
from oqqo import by_name, preimage


def context(*names):
    return QFAbvContext(tuple(Declaration(name, BOOL) for name in names))


class AdapterTests(unittest.TestCase):
    def test_guarded_preimage_and_target_order(self):
        source = context("enabled", "value")
        target = context("result", "valid")
        enabled = TypedExpr.var("enabled", BOOL)
        value = TypedExpr.var("value", BOOL)
        adapter = by_name(source, target, enabled, {"valid": enabled, "result": value})
        result = target.expression(TypedExpr.var("result", BOOL), BoolSort())
        always = target.expression(TypedExpr.bool_lit(True), BoolSort())

        for guard, bit in product((False, True), repeat=2):
            with self.subTest(guard=guard, bit=bit):
                state = QFAbvValuation(source, (guard, bit))
                output = eval_adapter(adapter, state)
                expected = QFAbvValuation(target, (bit, True)) if guard else None
                self.assertEqual(output, expected)
                for question in (result, always):
                    self.assertEqual(
                        eval_expr(preimage(adapter, question), state),
                        output is not None and eval_expr(question, output),
                    )

    def test_rejects_ambiguous_contexts(self):
        unique = context("x")
        duplicate = context("x", "x")
        yes = TypedExpr.bool_lit(True)
        for source, target in ((unique, duplicate), (duplicate, unique)):
            with self.assertRaisesRegex(ValueError, "ambiguous named context"):
                by_name(source, target, yes, {"x": yes})

    def test_rejects_missing_and_extra_readings(self):
        yes = TypedExpr.bool_lit(True)
        for readings in ({}, {"x": yes, "extra": yes}):
            with self.assertRaisesRegex(ValueError, "unmatched readings"):
                by_name(context(), context("x"), yes, readings)
