----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    10:00:08 05/28/2018 
-- Design Name: 
-- Module Name:    clk_src - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 
--
-- Dependencies: 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity CLK_SRC is
               Port (
                     PLL_SDA     :   Out   Std_logic ;
                     PLL_SCK     :   Out   Std_logic ;
                     PLL_STROBE  :   Out   Std_logic ;
                     DB_T       :   In    Std_logic_vector(23 downto 0) ;
                     CLK         :   In    Std_logic ;
                     RST         :   In    Std_logic ;
                     Init_OK     :   Out   Std_logic
                    ) ;
                     
end CLK_SRC ;

architecture ARCH of CLK_SRC is

Signal   Shift   :   Std_logic_vector(23 downto 0) ;
Signal   SW      :   Std_logic ;
Signal   Timer   :   Integer range 0 to 31 ;

Type     PLL_State   is (KD,K0, K1, K2, K3) ;
Signal   DS      :   PLL_State ;

Signal   TM       :   Integer Range 0 to 20000000  ; 
Signal   clk_db_T   :   Std_logic_vector(23 downto 0) ;

Type     SM       is (T1, T2) ;--,t3,t4
Signal   TS       :   SM ;
signal   go       : std_logic;

begin

-- DB_T <= x"2135b3" ;

Process (RST, CLK)
  Begin
     If (RST = '0') then
         clk_db_T <= (others=>'0') ;
         TM     <=  0  ;
         TS     <=  T1 ;
         GO     <= '1' ;
     Elsif (Rising_Edge(CLK)) then
            Case TS is
                    When T1 =>
                            If (TM <= 10000000) then
                                TM     <= TM + 1 ; 
                                TS     <= T1   ;
                                GO     <= '0'  ;
                                clk_db_T <= DB_T ;
                            Else
                                TS     <=  T2 ;
                                TM     <=  0  ;
                                GO     <= '1' ;
                            End if ;
                    When T2 =>
                            If (clk_db_T = DB_T) then
                                GO     <= '1' ;
                                TS     <=  T2 ;
                            Else
                                TS     <=  T1 ;                               
                                GO     <= '0' ;
                            End if ;
                    -- when t3 =>
                                -- TS     <=  T4 ;                               
                                -- GO     <= '0' ; 
                    -- when t4 =>
                                -- TS     <=  T2 ;                               
                                -- GO     <= '1' ;					
							
             End Case ;
     End if ;
End process ;



PLL_SCK <= CLK When (SW = '1') Else '0' ;

process(clk)
begin
  if clk'event and clk='1' then
     PLL_SDA <= Shift(23) ;
  end if; 
end process;


Process (RST, CLK,go)
variable cnt : integer range 0 to 30000000;
  Begin
     If (RST = '0') or go ='0' Then
         SW         <= '0' ;
         Shift      <= (Others => '0') ;
         Init_OK    <= '0' ;
         PLL_STROBE <= '0' ;
         Timer      <=  0  ;
									cnt := 0;
         DS         <=  KD ;
     Elsif (falling_Edge(CLK)) Then 
            Case DS is
	              WHEN KD =>
			              IF cnt < 2000000 THEN
																	   cnt := cnt +1;
					               DS <= KD;
				             ELSE
																	   cnt := 0;
				                DS<=K0;
				             END IF;		
               When K0 =>
                    Shift <=  DB_T ;
                    SW    <= '1' ;
                    DS    <=  K1 ;
               When K1 =>
                  If (Timer < 23) Then
                      Timer <= Timer + 1 ;
                      DS    <= K1 ;
                      Shift(23 downto 1) <= Shift(22 downto 0) ;
                  Else
                      SW <= '0' ;
                      Timer <= 0  ;
                      DS    <= K2 ;
                  End if ;

               When K2 =>
                      SW <= '0' ;
                  If (Timer < 31) Then
                      Timer <= Timer + 1 ;
                      DS    <= K2 ;
                  Else
                      Timer <= 0  ;
                      DS    <= K3 ;
                  End if ;
                      PLL_STROBE <= '1' ;

               When K3 =>
                      DS         <=  K3 ; 
                      PLL_STROBE <= '0' ;
                      Init_OK    <= '1' ;
            End case ;
     End if ;
End process ;


end ARCH;


