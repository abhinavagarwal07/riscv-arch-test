    //////////////////////////////////////////////////////////////////////////////////
    // cp_custom_ls_indexed_wraparound_eew32
    //////////////////////////////////////////////////////////////////////////////////

    `ifdef UDB_MXLEN_32
        indexed_address_wraparound: coverpoint
            ({1'b0, ins.current.rs1_val[31:0]} +
             {1'b0, 32'(get_vr_element_zero_eew(ins.hart, ins.issue, ins.current.vs2_val, 32))} >
             33'hFFFFFFFF) iff (ins.current.insn[25] == 1'b1) {
            bins carry = {1'b1};
        }

        cp_custom_ls_indexed_wraparound_eew32: cross std_vec, indexed_address_wraparound;
    `endif

    //// end cp_custom_ls_indexed_wraparound_eew32 ////////////////////////////////////
