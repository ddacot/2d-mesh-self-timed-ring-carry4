-----------------------------------------------------------------------------
-- Title      : FPGA TDC
-- Copyright © 2015 Harald Homulle / Edoardo Charbon
-----------------------------------------------------------------------------
-- This file is part of FPGA TDC.
-----------------------------------------------------------------------------
-- File       : fine_tdc.vhd
-- Platform   : FPGA (tested on Spartan 6 and Artix 7)
-----------------------------------------------------------------------------
-- Description:
-- Delayline based TDC with double-latched output
-----------------------------------------------------------------------------

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_arith.ALL;
USE ieee.math_real.ALL;

LIBRARY unisim;
USE unisim.vcomponents.ALL;

ENTITY fine_tdc IS
  GENERIC (
    STAGES  : INTEGER := 512;
    Xoff    : INTEGER := 44;
    Yoff    : INTEGER := 24
  );
  PORT (
    trigger         : IN  std_logic;
    reset           : IN  std_logic;
    clock           : IN  std_logic;
    latched_output  : OUT std_logic_vector(STAGES-1 DOWNTO 0)
  );
END fine_tdc;

ARCHITECTURE behaviour OF fine_tdc IS

  ATTRIBUTE LOC             : string;
  ATTRIBUTE keep_hierarchy  : string;
  ATTRIBUTE keep_hierarchy OF behaviour : ARCHITECTURE IS "true";

  SIGNAL unreg : std_logic_vector(STAGES-1 DOWNTO 0);
  SIGNAL reg   : std_logic_vector(STAGES-1 DOWNTO 0);

BEGIN

  -----------------------------------------------------------------------------
  -- Carry delay line
  -----------------------------------------------------------------------------
  carry_delay_line : FOR i IN 0 TO STAGES/4-1 GENERATE

    first_carry4 : IF i = 0 GENERATE
      ATTRIBUTE LOC OF delayblock : LABEL IS
        "SLICE_X"&INTEGER'image(Xoff)&"Y"&INTEGER'image(Yoff+i);
    BEGIN
      delayblock : CARRY4
        PORT MAP (
          CO     => unreg(3 DOWNTO 0),
          CI     => '0',
          CYINIT => trigger,
          DI     => "0000",
          S      => "1111"
        );
    END GENERATE;

    next_carry4 : IF i > 0 GENERATE
      ATTRIBUTE LOC OF delayblock : LABEL IS
        "SLICE_X"&INTEGER'image(Xoff)&"Y"&INTEGER'image(Yoff+i);
    BEGIN
      delayblock : CARRY4
        PORT MAP (
          CO     => unreg(4*(i+1)-1 DOWNTO 4*i),
          CI     => unreg(4*i-1),
          CYINIT => '0',
          DI     => "0000",
          S      => "1111"
        );
    END GENERATE;

  END GENERATE;

  -----------------------------------------------------------------------------
  -- Double-latching (synchronous reset, FDRE)
  -----------------------------------------------------------------------------
  latch : FOR j IN 0 TO STAGES-1 GENERATE

    -- First register stage
    FDR_1 : FDRE
      GENERIC MAP (
        INIT => '0'
      )
      PORT MAP (
        C  => clock,
        CE => '1',
        R  => '0',
        D  => unreg(j) AND NOT reset,  -- synchronous clear
        Q  => reg(j)
      );

    -- Second register stage
    FDR_2 : FDRE
      GENERIC MAP (
        INIT => '0'
      )
      PORT MAP (
        C  => clock,
        CE => '1',
        R  => '0',
        D  => reg(j) AND NOT reset,    -- synchronous clear
        Q  => latched_output(j)
      );

  END GENERATE;

END behaviour;
