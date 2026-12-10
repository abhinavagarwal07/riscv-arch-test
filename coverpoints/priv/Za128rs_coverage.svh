///////////////////////////////////////////////
// RISC-V Architectural Functional Coverage Covergroups
//
// Based on Za64rs coverage by Ammarah Wakeel.
// Copyright (C) 2026 Harvey Mudd College, 10x Engineers, UET Lahore, Habib University
// SPDX-License-Identifier: Apache-2.0
//
// Description: Za128rs reservation-set size limit
///////////////////////////////////////////////

`define COVER_ZA128RS

covergroup Za128rs_cg with function sample(ins_t ins);
    option.per_instance = 0;
    `include "general/RISCV_coverage_standard_coverpoints.svh"

    lr_w_instr: coverpoint ins.prev.insn {
        wildcard bins lr_w = {LR_W};
    }
    sc_w_instr: coverpoint ins.current.insn {
        wildcard bins sc_w = {SC_W};
    }
    // Low address bits of the LR, sampled for each direction of the SC.
    lr_off_w: coverpoint ins.prev.rs1_val[6:0] {
        bins off[] = {[7'd0 : 7'd124]} with (item % 4 == 0);
    }
    sc_direction: coverpoint (ins.current.rs1_val > ins.prev.rs1_val) {
        bins higher = {1} iff (ins.current.rs1_val - ins.prev.rs1_val == 128);
        bins lower = {0} iff (ins.prev.rs1_val - ins.current.rs1_val == 128);
    }
    cp_za128rs: cross sc_w_instr, lr_w_instr, lr_off_w, sc_direction;

    `ifdef UDB_MXLEN_64
    lr_d_instr: coverpoint ins.prev.insn {
        wildcard bins lr_d = {LR_D};
    }
    sc_d_instr: coverpoint ins.current.insn {
        wildcard bins sc_d = {SC_D};
    }
    lr_off_d: coverpoint ins.prev.rs1_val[6:0] {
        bins off[] = {[7'd0 : 7'd120]} with (item % 8 == 0);
    }
    cp_za128rs_d: cross sc_d_instr, lr_d_instr, lr_off_d, sc_direction;
    `endif

endgroup

function void za128rs_sample(int hart, int issue, ins_t ins);
    if (!ins.prev.trap && !ins.current.trap) Za128rs_cg.sample(ins);
endfunction
