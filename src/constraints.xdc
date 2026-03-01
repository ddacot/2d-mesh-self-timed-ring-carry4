








set_property BEL CARRY4 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/STR}]
set_property LOC SLICE_X35Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/STR}]




set_property BEL A5LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/stage_inst[0].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X35Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/stage_inst[0].cmuller/LUT6_2_inst}]

create_pblock TRNG
resize_pblock [get_pblocks TRNG] -add {SLICE_X34Y32:SLICE_X35Y35}

set_property BEL CARRY4 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/STR}]
set_property LOC SLICE_X34Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/STR}]
set_property BEL CARRY4 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/STR}]
set_property LOC SLICE_X35Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/STR}]





set_property BEL A5LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/stage_inst[0].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X34Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/stage_inst[0].cmuller/LUT6_2_inst}]
set_property BEL B5LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/stage_inst[1].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X34Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/stage_inst[1].cmuller/LUT6_2_inst}]


set_property BEL A5LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/stage_inst[0].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X34Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/stage_inst[0].cmuller/LUT6_2_inst}]
set_property BEL C5LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/stage_inst[2].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X34Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/stage_inst[2].cmuller/LUT6_2_inst}]
set_property BEL CARRY4 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/STR}]
set_property LOC SLICE_X34Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/STR}]

set_property BEL B5LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/stage_inst[1].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X35Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/stage_inst[1].cmuller/LUT6_2_inst}]
set_property BEL C5LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/stage_inst[2].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X35Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/stage_inst[2].cmuller/LUT6_2_inst}]
set_property BEL A5LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/stage_inst[0].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X35Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/stage_inst[0].cmuller/LUT6_2_inst}]
set_property BEL B5LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/stage_inst[1].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X34Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/stage_inst[1].cmuller/LUT6_2_inst}]
set_property BEL C5LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/stage_inst[2].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X34Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/stage_inst[2].cmuller/LUT6_2_inst}]
set_property BEL C5LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/stage_inst[2].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X35Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/stage_inst[2].cmuller/LUT6_2_inst}]
set_property BEL B5LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/stage_inst[1].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X35Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/stage_inst[1].cmuller/LUT6_2_inst}]

set_property BEL D5LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/stage_inst[3].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X34Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/stage_inst[3].cmuller/LUT6_2_inst}]
set_property BEL D5LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/stage_inst[3].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X35Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/stage_inst[3].cmuller/LUT6_2_inst}]
set_property BEL D5LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/stage_inst[3].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X34Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/stage_inst[3].cmuller/LUT6_2_inst}]
set_property BEL D5LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/stage_inst[3].cmuller/LUT6_2_inst}]
set_property LOC SLICE_X35Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/stage_inst[3].cmuller/LUT6_2_inst}]





set_property BEL A6LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[6].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[6].ddcx1/otpt_inferred_i_2}]
set_property BEL B6LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[4].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[4].ddcx1/otpt_inferred_i_2}]
set_property BEL C6LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[2].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[2].ddcx1/otpt_inferred_i_2}]
set_property BEL D6LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[0].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[0].ddcx1/otpt_inferred_i_2}]
set_property BEL A5LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[6].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[6].ddcx1/otpt_inferred_i_1}]
set_property BEL B5LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[4].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[4].ddcx1/otpt_inferred_i_1}]
set_property BEL C5LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[2].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[2].ddcx1/otpt_inferred_i_1}]
set_property BEL D5LUT [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[0].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk2[0].ddcx1/otpt_inferred_i_1}]
set_property BEL CARRY4 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk1[0].XOR}]
set_property LOC SLICE_X34Y34 [get_cells {custom_ip_top/carrystr/genblk1[2].stra/genblk1[0].XOR}]
set_property BEL CARRY4 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk1[0].XOR}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk1[0].XOR}]
set_property BEL A6LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[6].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[6].ddcx1/otpt_inferred_i_2}]
set_property BEL B6LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[4].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[4].ddcx1/otpt_inferred_i_2}]
set_property BEL C6LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[2].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[2].ddcx1/otpt_inferred_i_2}]
set_property BEL D6LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[0].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[0].ddcx1/otpt_inferred_i_2}]
set_property BEL A5LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[6].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[6].ddcx1/otpt_inferred_i_1}]
set_property BEL B5LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[4].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[4].ddcx1/otpt_inferred_i_1}]
set_property BEL C5LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[2].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[2].ddcx1/otpt_inferred_i_1}]
set_property BEL D5LUT [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[0].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X35Y35 [get_cells {custom_ip_top/carrystr/genblk1[3].stra/genblk2[0].ddcx1/otpt_inferred_i_1}]
set_property BEL CARRY4 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk1[0].XOR}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk1[0].XOR}]
set_property BEL A6LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[6].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[6].ddcx1/otpt_inferred_i_2}]
set_property BEL B6LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[4].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[4].ddcx1/otpt_inferred_i_2}]
set_property BEL C6LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[2].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[2].ddcx1/otpt_inferred_i_2}]
set_property BEL D6LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[0].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[0].ddcx1/otpt_inferred_i_2}]
set_property BEL A5LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[6].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[6].ddcx1/otpt_inferred_i_1}]
set_property BEL B5LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[4].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[4].ddcx1/otpt_inferred_i_1}]
set_property BEL C5LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[2].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[2].ddcx1/otpt_inferred_i_1}]
set_property BEL D5LUT [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[0].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X35Y33 [get_cells {custom_ip_top/carrystr/genblk1[1].stra/genblk2[0].ddcx1/otpt_inferred_i_1}]
set_property BEL CARRY4 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk1[0].XOR}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk1[0].XOR}]
set_property BEL A6LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[6].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[6].ddcx1/otpt_inferred_i_2}]
set_property BEL B6LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[4].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[4].ddcx1/otpt_inferred_i_2}]
set_property BEL C6LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[2].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[2].ddcx1/otpt_inferred_i_2}]
set_property BEL D6LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[0].ddcx1/otpt_inferred_i_2}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[0].ddcx1/otpt_inferred_i_2}]
set_property BEL A5LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[6].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[6].ddcx1/otpt_inferred_i_1}]
set_property BEL B5LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[4].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[4].ddcx1/otpt_inferred_i_1}]
set_property BEL C5LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[2].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[2].ddcx1/otpt_inferred_i_1}]
set_property BEL D5LUT [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[0].ddcx1/otpt_inferred_i_1}]
set_property LOC SLICE_X34Y32 [get_cells {custom_ip_top/carrystr/genblk1[0].stra/genblk2[0].ddcx1/otpt_inferred_i_1}]
