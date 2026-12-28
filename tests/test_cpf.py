"""Modelo local da regra COBOL, sem emulacao de CICS ou z/OS."""
import csv
from pathlib import Path
import unittest


def valida_entrada(entrada):
    if len(entrada) > 80:
        return "ERRO NA RECEPCAO DOS DADOS"
    if len(entrada) != 16:
        return "USO: CPF1 99999999999"
    if entrada[:4] != "CPF1":
        return "TRANSACAO INVALIDA"
    if entrada[4] != " ":
        return "INFORME UM ESPACO APOS CPF1"
    cpf = entrada[5:]
    if not all("0" <= c <= "9" for c in cpf):
        return "CPF DEVE CONTER 11 DIGITOS"
    if len(set(cpf)) == 1:
        return "CPF INVALIDO"
    digitos = list(map(int, cpf))
    resto = sum(d * p for d, p in zip(digitos[:9], range(10, 1, -1))) % 11
    dv1 = 0 if resto < 2 else 11 - resto
    resto = (sum(d * p for d, p in zip(digitos[:9], range(11, 2, -1))) + dv1 * 2) % 11
    dv2 = 0 if resto < 2 else 11 - resto
    return "CPF OK" if digitos[9:] == [dv1, dv2] else "CPF INVALIDO"


class TestCPF(unittest.TestCase):
    def test_casos_do_laboratorio(self):
        with Path(__file__).with_name("casos.csv").open(encoding="utf-8", newline="") as f:
            for caso in csv.DictReader(f):
                with self.subTest(entrada=caso["entrada"]):
                    self.assertEqual(valida_entrada(caso["entrada"]), caso["esperado"])

    def test_limite_do_buffer(self):
        self.assertEqual(valida_entrada("CPF1 " + "0" * 76), "ERRO NA RECEPCAO DOS DADOS")

    def test_separador(self):
        self.assertEqual(valida_entrada("CPF1-52998224725"), "INFORME UM ESPACO APOS CPF1")

    def test_repetidos(self):
        for d in "0123456789":
            with self.subTest(d=d):
                self.assertEqual(valida_entrada("CPF1 " + d * 11), "CPF INVALIDO")


if __name__ == "__main__":
    unittest.main(verbosity=2)
