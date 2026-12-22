# 🏥 Clínica Médica

Banco de dados em MySQL para o controle de uma clínica médica: pacientes, médicos, consultas e pedidos de exame.

## Funcionalidades

- Cadastro de pacientes e seus planos de saúde
- Cadastro de médicos e especialidades
- Agendamento de consultas pela procedure `agendar_consulta`
- Catálogo de exames com preços
- Pedidos de exame ligados às consultas
- Preenchimento automático do valor do exame (trigger)
- Usuário de banco com acesso restrito para a recepção

## Tecnologias

- MySQL
- SQL

## Modelo de dados

```mermaid
erDiagram
    PACIENTE ||--o{ CONSULTA : realiza
    MEDICO ||--o{ CONSULTA : atende
    CONSULTA ||--o{ PEDIDO_EXAME : gera
    EXAME ||--o{ PEDIDO_EXAME : "é solicitado em"

    PACIENTE {
        varchar cpf PK
        varchar nome_paciente
        varchar telefone
        int numero_plano
        varchar nome_plano
        varchar tipo_plano
    }
    MEDICO {
        int crm PK
        varchar nome_medico
        varchar especialidade
    }
    CONSULTA {
        int numero_consulta PK
        date data_consulta
        time horario_consulta
        varchar fk_paciente_cpf FK
        int fk_medico_crm FK
    }
    EXAME {
        int codigo PK
        varchar especificacao
        decimal preco
    }
    PEDIDO_EXAME {
        int numero_pedido PK
        text resultado
        date data_exame
        decimal valor_pagar
        int fk_consulta_numero_consulta FK
        int fk_exame_codigo FK
    }
```

## Como executar

### Pré-requisitos

- Servidor MySQL instalado e em execução
- Um usuário com permissão para criar bancos e usuários (por exemplo, `root`)

### Passos

```bash
git clone https://github.com/ArthurFelis/Clinica-Medica-.git
cd Clinica-Medica-
mysql -u root -p < clinica.sql
```

No MySQL Workbench, abra o arquivo `clinica.sql` e execute o script completo.

O script cria o banco `clinica_medica`, as tabelas, o trigger, a procedure, o usuário `recepcao` e insere dados de teste. Ele foi feito para uma instalação nova: se o banco ou o usuário já existirem, a execução falha.

## Exemplos de uso

### Agendar uma consulta

```sql
USE clinica_medica;

-- número da consulta, data, horário, CPF do paciente, CRM do médico
CALL agendar_consulta(2, '2026-05-20', '09:30:00', '111.111.111-11', 12345);
```

### Pedir um exame

O campo `valor_pagar` não precisa ser informado: o trigger `trg_valor_exame` copia o preço cadastrado na tabela `exame`.

```sql
INSERT INTO pedido_exame
    (numero_pedido, resultado, data_exame, fk_consulta_numero_consulta, fk_exame_codigo)
VALUES
    (2, 'Aguardando resultado', '2026-05-21', 2, 1);
```

### Listar a agenda de consultas

```sql
SELECT c.data_consulta, c.horario_consulta, p.nome_paciente, m.nome_medico, m.especialidade
FROM consulta c
JOIN paciente p ON p.cpf = c.fk_paciente_cpf
JOIN medico m ON m.crm = c.fk_medico_crm
ORDER BY c.data_consulta, c.horario_consulta;
```

## Controle de acesso

| Usuário | Tabela | Permissões |
|---|---|---|
| `recepcao` | `consulta` | `SELECT`, `INSERT` |
| `recepcao` | `paciente` | `SELECT` |

> ⚠️ A senha definida no script (`123456`) serve apenas para testes. Troque-a antes de usar o banco em qualquer ambiente real.

## Estrutura do repositório

```
.
├── clinica.sql   # criação do banco, regras e dados de teste
└── README.md
```

## Autor

Arthur Felis — [@ArthurFelis](https://github.com/ArthurFelis)
