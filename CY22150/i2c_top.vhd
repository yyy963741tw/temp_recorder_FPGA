library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;

entity i2c_top is
  port(rst           : in    std_logic;
       osc_int       : in    std_logic;
       flag_AC74     : in    std_logic;
       clk_rom1      : in    std_logic_vector(7 downto 0);
       clk_rom2      : in    std_logic_vector(7 downto 0);
       clk_rom3      : in    std_logic_vector(7 downto 0);
       clk_rom4      : in    std_logic_vector(7 downto 0);
       clk_rom5      : in    std_logic_vector(7 downto 0);
       clk_rom6      : in    std_logic_vector(7 downto 0);
       clk_rom7      : in    std_logic_vector(7 downto 0);
       clk_rom8      : in    std_logic_vector(7 downto 0);
       clk_rom9      : in    std_logic_vector(7 downto 0);
       clk_rom10     : in    std_logic_vector(7 downto 0);
       clk_rom11     : in    std_logic_vector(7 downto 0);
	      busy_o        : out   std_logic;
       -- clk_parameter : in    std_logic_VECTOR(175 DOWNTO 0); 
       SDA           : inout std_logic;              -- Serial Data Line of the I2C bus
       SCL           : inout std_logic               -- Serial Clock Line of the I2C bus
                       );
end i2c_top;

architecture behave of i2c_top is

component i2c_master 
 PORT(
    clk       : IN     STD_LOGIC;                    --system clock
    reset_n   : IN     STD_LOGIC;                    --active low reset
    ena       : IN     STD_LOGIC;                    --latch in command
    addr      : IN     STD_LOGIC_VECTOR(6 DOWNTO 0); --address of target slave
    rw        : IN     STD_LOGIC;                    --'0' is write, '1' is read
    data_wr   : IN     STD_LOGIC_VECTOR(7 DOWNTO 0); --data to write to slave
    busy      : OUT    STD_LOGIC;                    --indicates transaction in progress
    data_rd   : OUT    STD_LOGIC_VECTOR(7 DOWNTO 0); --data read from slave
    ack_error : BUFFER STD_LOGIC;                    --flag if improper acknowledge from slave
    sda       : INOUT  STD_LOGIC;                    --serial data output of i2c bus
    scl       : INOUT  STD_LOGIC);                   --serial clock output of i2c bus

end component;

signal ena    : std_logic;
signal busy   : std_logic;
signal rw     : std_logic;
signal data_i : std_logic_vector(7 downto 0);
signal data_o : std_logic_vector(7 downto 0);
signal ack_error : std_logic;
signal set_num   : integer range  0 to 255;
signal groups_cnt : integer range 0 to 15;
signal AC74_reg  : std_logic_vector(1 downto 0);
signal AC74_fall : std_logic;

signal addr_var  : std_logic_vector(7 downto 0);
signal addr_num  : integer range 0 to 3;


   type datas_rom is array(0 to 21) of std_logic_vector(7 downto 0);
  signal data_rom : datas_rom
      :=(
         -- x"09",x"11",x"0C",x"0A",x"12",x"30",x"13",x"80",x"40",x"C0",x"41",x"0E",x"42",x"80",x"44",x"24",x"45",x"00",x"46",x"3F",x"47",x"08" --37M
      -- x"09",x"11",x"0C",x"08",x"12",x"30",x"13",x"80",x"40",x"C8",x"41",x"F1",x"42",x"97",x"44",x"D8",x"45",x"00",x"46",x"3F",x"47",x"08" --98.2M
      x"09",x"11",x"0C",x"04",x"12",x"30",x"13",x"80",x"40",x"C0",x"41",x"09",x"42",x"80",x"44",x"48",x"45",x"00",x"46",x"3F",x"47",x"08" --135M
         -- x"09",x"11",x"0C",x"04",x"12",x"30",x"13",x"80",x"40",x"C0",x"41",x"0B",x"42",x"00",x"44",x"48",x"45",x"00",x"46",x"3F",x"47",x"08" --150M
         -- x"09",x"11",x"0C",x"08",x"12",x"30",x"13",x"80",x"40",x"C0",x"41",x"04",x"42",x"00",x"44",x"24",x"45",x"00",x"46",x"3F",x"47",x"08" --20M
      -- x"09",x"11",x"0C",x"04",x"12",x"30",x"13",x"80",x"40",x"C0",x"41",x"0D",x"42",x"00",x"44",x"48",x"45",x"00",x"46",x"3F",x"47",x"08" --170M
         );

 signal SEDSTDBY : std_logic;
 signal clk_100K : std_logic; 
 signal clk_10s : std_logic; 
 signal clk_10s_pre : std_logic; 
  
Type       iic_s           Is   (iic_0, iic_1, iic_2, iic_3, iic_4, iic_5, iic_6, iic_7, iic_8, iic_9, iic_10) ; --iic_wait2,, iic_wait, iic_7, iic_8
Signal     iic_st           :     iic_s ;
signal iic_go : std_logic;  
 
signal read_num  : integer range 0 to 255;
signal write_num : integer range 0 to 255;
signal write_go  : std_logic ;
signal read_go   : std_logic ;
  
begin
busy_o <=busy;
clk_100K<= osc_int;

data_rom(21) <= clk_rom11;
data_rom(19) <= clk_rom10;
data_rom(17) <= clk_rom9 ;
data_rom(15) <= clk_rom8 ;
data_rom(13) <= clk_rom7 ;
data_rom(11) <= clk_rom6 ;
data_rom( 9) <= clk_rom5 ;
data_rom( 7) <= clk_rom4 ;
data_rom( 5) <= clk_rom3 ;
data_rom( 3) <= clk_rom2 ;
data_rom( 1) <= clk_rom1 ;

-- process(rst,osc_int)
-- variable cnt : integer range 0 to 280000000;

-- begin 
  -- if rst = '0' then
     -- cnt :=0;
     -- clk_10s_pre <= '0';
     -- clk_10s <= '0';
  -- elsif osc_int'event and osc_int = '1' then
     -- clk_10s_pre <= clk_10s;
     -- if cnt < 280000000 then 
	       -- cnt := cnt +1;
	    -- else 
        -- cnt := 0;
     -- end if;
     -- if cnt = 280000000 then        
        -- clk_10s <= '0';
     -- elsif cnt > 140000000 then  
        -- clk_10s <= '1';     
     -- end if;   
  -- end if;
-- end process;

process(rst,clk_100K)
begin
  if rst ='0' then 
     AC74_reg <= "00";
  elsif clk_100K'event and clk_100K = '1' then 
     AC74_reg(1) <= AC74_reg(0);
     AC74_reg(0) <= flag_AC74;      
  end if;
end process; 

AC74_fall <= '1' when AC74_reg = "10" else '0';

--iic 流程 --
-------------------------						
        -- wirte
-------------------------	
write_num <= 2;  -- 寫入筆數
write_go  <= '1';--iic_go; -- 0 不寫入 ，1寫入
set_num   <= (2*groups_cnt + write_num);

process(rst,clk_100K,write_go)
  variable loop_cnt : integer range 0 to 255;

  variable cnt  : integer range 0 to 1000000;
begin
  if rst ='0' or AC74_fall = '1' then -- clk_10s /= clk_10s_pre then -- 
     ena     <= '0';
	 rw      <= '0';
	 cnt := 0;
	 addr_var   <= x"69";
	 data_i     <= data_rom(loop_cnt);
	 loop_cnt := 0;
     groups_cnt <= 0;
	 iic_st   <= iic_0;
	 addr_num <= 0;
  elsif clk_100K'event and clk_100K = '1' then
     case iic_st is
        when iic_0 =>
           if cnt < 1000 then 
	            cnt := cnt +1;
		           iic_go <= '0';
				         iic_st   <= iic_0;
	          else 
	            cnt := 0;
		           iic_go <= '1';
				         iic_st   <= iic_1;
           end if;

        when iic_1 =>	   
	            ena     <= '1';
             iic_st   <= iic_2;

        when iic_2 =>	   
		           data_i     <= data_rom(loop_cnt);
             rw         <=   '0';
			          iic_st   <= iic_3;	
			
	      	when iic_3 =>
           if busy = '1' then			
	      		    iic_st   <= iic_3;
	      	   else
	      	     rw      <= '0';				
             iic_st   <= iic_4;
	      	   end if; 
	      		
	       when iic_4 =>	
	      	   if loop_cnt <set_num then
	      		    loop_cnt := loop_cnt+1;
             iic_st   <= iic_5;
           else
                    	
	      		    ena      <= '0';			  
	      		    iic_st   <= iic_6;
	      	  	end if;	    
	        
       when iic_5 =>   	          
           if busy = '1' then			
			          iic_st   <= iic_2;
			        else
			          rw      <= '0';
             iic_st   <= iic_5;
			        end if;
			
       when iic_6 =>
	          if groups_cnt <10 then 
		           groups_cnt <= groups_cnt +1;
	            ena      <= '0';
	            iic_st   <= iic_0;
		         else
		           ena      <= '0';
			          groups_cnt <= 0;
	            iic_st   <= iic_7;
		         end if;
		  
       when iic_7 =>
	           loop_cnt := 0;
			   addr_var   <= x"6A";
	           addr_num   <= addr_num +1;
	        if addr_num >1 then			
	           iic_st   <= iic_8;
	        else 
			   	
			   iic_st   <= iic_0;
            end if;
		when iic_8=>
			iic_st   <= iic_8;
			
			
			
 	   
	   when others =>
	        iic_st   <= iic_1;

    end case;
  end if;
end process; 


I2C_Top_1 : i2c_master port map
   (clk       =>osc_int  , 
    reset_n   =>iic_go   , 
    addr      =>addr_var(6 downto 0) ,--"1101001", 69 6a  
     
	  ena       =>ena      ,
      rw        =>rw       , 
      data_wr   =>data_i  , 
      busy      =>busy     , 
      data_rd   =>data_o  , 
    ack_error =>ack_error, 
    sda       =>sda      ,      
    scl       =>scl );      
               
		
end behave;
