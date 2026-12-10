##################################
# priv/extensions/Za128rs.py
# Based on the Za64rs generator by Ammarah Wakeel.
# SPDX-License-Identifier: Apache-2.0
##################################

"""Test the Za128rs upper bound using LR and SC addresses 128 bytes apart."""

from testgen.asm.helpers import comment_banner, write_sigupd
from testgen.data.state import TestData
from testgen.data.test_chunk import TestChunk
from testgen.priv.registry import add_priv_test_generator

_MAX_RESERVATION_BYTES = 128


def _reservation_tests(test_data: TestData, width: str, step: int, coverpoint: str, data_imm: str) -> list[str]:
    base, lr_addr, sc_addr, src, dest = test_data.int_regs.get_registers(5)
    store, load = ("sw", "lw") if width == "w" else ("sd", "ld")
    lines = [
        comment_banner(coverpoint, f"sc.{width} 128 bytes from lr.{width} must fail and leave memory unchanged."),
        f"LA(x{base}, scratch)",
        f"LI(x{src}, {data_imm})",
        "",
    ]
    # Use both directions within the first 256 bytes of aligned scratch space.
    for offset in range(0, _MAX_RESERVATION_BYTES, step):
        upper = offset + _MAX_RESERVATION_BYTES
        for lr_offset, sc_offset, direction in [(offset, upper, "higher"), (upper, offset, "lower")]:
            label = test_data.add_testcase(f"lr{offset}_sc_{direction}", coverpoint, "Za128rs_cg")
            lines.extend(
                [
                    f"addi x{lr_addr}, x{base}, {lr_offset}",
                    f"addi x{sc_addr}, x{base}, {sc_offset}",
                    f"xori x{dest}, x{src}, -1 # canary is the complement of the SC data",
                    f"{store} x{dest}, 0(x{sc_addr})",
                    f"lr.{width} x0, (x{lr_addr})",
                    label,
                    f"sc.{width} x{dest}, x{src}, (x{sc_addr})",
                    write_sigupd(dest, test_data),
                    f"{load} x{dest}, 0(x{sc_addr})",
                    write_sigupd(dest, test_data),
                    "",
                ]
            )
    test_data.int_regs.return_registers([base, lr_addr, sc_addr, src, dest])
    return lines


@add_priv_test_generator("Za128rs", required_extensions=["Zalrsc", "Za128rs"])
def make_za128rs(test_data: TestData) -> list[TestChunk]:
    """Generate word and RV64 doubleword tests for Za128rs."""
    chunk = test_data.begin_test_chunk()
    chunk.code.extend(_reservation_tests(test_data, "w", 4, "cp_za128rs", "0xA5A5A5A5"))
    chunk.code.append("#if __riscv_xlen == 64")
    chunk.code.extend(_reservation_tests(test_data, "d", 8, "cp_za128rs_d", "0xA5A5A5A5A5A5A5A5"))
    chunk.code.extend(["#endif", ""])
    return [test_data.end_test_chunk()]
