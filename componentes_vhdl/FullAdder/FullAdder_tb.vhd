-----------------------------------------------------------------------
-- Testbench: Full Adder
-- Descrição: Testbench para o somador completo parametrizável
-- Autor: Mikael Fontoura
-- Data: 2026-06-16
------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FullAdder_tb is
end FullAdder_tb;

architecture Behavioral of FullAdder_tb is
    constant N : integer := 4;

    signal A    : STD_LOGIC_VECTOR(N-1 downto 0) := (others => '0');
    signal B    : STD_LOGIC_VECTOR(N-1 downto 0) := (others => '0');
    signal Cin  : STD_LOGIC := '0';
    signal Sum  : STD_LOGIC_VECTOR(N-1 downto 0);
    signal Cout : STD_LOGIC;

begin
    Somador: entity work.FullAdder
        generic map (N => N)
        port map (
            A => A,
            B => B,
            Cin => Cin,
            Sum => Sum,
            Cout => Cout
        );

    stimulus: process
        -- Executa um caso e confere o módulo 2^N e o carry-out.
        procedure verificar(
            constante_a : in STD_LOGIC_VECTOR(N-1 downto 0);
            constante_b : in STD_LOGIC_VECTOR(N-1 downto 0);
            constante_cin : in STD_LOGIC;
            valor_esperado : in integer;
            carry_esperado : in STD_LOGIC;
            descricao : in string
        ) is
            variable soma_modulo : STD_LOGIC_VECTOR(N-1 downto 0);
        begin
            A <= constante_a;
            B <= constante_b;
            Cin <= constante_cin;
            wait for 10 ns;

            soma_modulo := std_logic_vector(to_unsigned(valor_esperado mod (2**N), N));

            assert Sum = soma_modulo
                report "Soma incorreta em " & descricao
                       & "; esperado=" & integer'image(to_integer(unsigned(soma_modulo)))
                       & ", recebido=" & integer'image(to_integer(unsigned(Sum)))
                severity error;

            assert Cout = carry_esperado
                report "Carry incorreto em " & descricao
                       & "; esperado=" & std_logic'image(carry_esperado)
                       & ", recebido=" & std_logic'image(Cout)
                severity error;
        end procedure;
    begin
        -- Uso unsigned: soma sem carry-in.
        verificar("0000", "0000", '0', 0, '0', "zero");
        verificar("0011", "0101", '0', 8, '0', "unsigned normal");

        -- Uso unsigned: carry-in ativo.
        verificar("0101", "0011", '1', 9, '0', "carry-in");

        -- Uso unsigned: estouro gera Cout='1'.
        verificar("1111", "0001", '0', 16, '1', "unsigned overflow");

        -- Interpretação signed: 7 + 1 = -8 em módulo 16.
        verificar("0111", "0001", '0', 8, '0', "signed overflow positivo");

        -- Interpretação signed: -7 + -1 = -8 em módulo 16.
        verificar("1001", "1111", '0', 24, '1', "signed negativos");

        -- Ponto fixo fictício Q2.2: 0.75 + 1.00 = 1.75.
        -- 0011 = 0.75, 0100 = 1.00 e 0111 = 1.75, com 2 bits fracionários.
        verificar("0011", "0100", '0', 7, '0', "ponto fixo Q2.2");

        report "Testbench do FullAdder concluido." severity note;
        wait;
    end process;

end Behavioral;