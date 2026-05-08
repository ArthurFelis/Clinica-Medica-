-- =====================================================
-- BANCO DE DADOS - CLÍNICA MÉDICA
-- =====================================================

CREATE DATABASE clinica_medica;

USE clinica_medica;

-- =====================================================
-- TABELA PACIENTE
-- =====================================================

CREATE TABLE paciente (

    cpf VARCHAR(14) PRIMARY KEY,
    nome_paciente VARCHAR(40) NOT NULL,
    telefone VARCHAR(15),
    numero_plano INTEGER,
    nome_plano VARCHAR(20),
    tipo_plano VARCHAR(10)

);

-- =====================================================
-- TABELA MEDICO
-- =====================================================

CREATE TABLE medico (

    crm INTEGER PRIMARY KEY,
    nome_medico VARCHAR(30) NOT NULL,
    especialidade VARCHAR(20)

);

-- =====================================================
-- TABELA CONSULTA
-- =====================================================

CREATE TABLE consulta (

    numero_consulta INTEGER PRIMARY KEY,
    data_consulta DATE NOT NULL,
    horario_consulta TIME NOT NULL,

    fk_paciente_cpf VARCHAR(14),
    fk_medico_crm INTEGER,

    CONSTRAINT fk_consulta_paciente
        FOREIGN KEY (fk_paciente_cpf)
        REFERENCES paciente(cpf),

    CONSTRAINT fk_consulta_medico
        FOREIGN KEY (fk_medico_crm)
        REFERENCES medico(crm)

);

-- =====================================================
-- TABELA EXAME
-- =====================================================

CREATE TABLE exame (

    codigo INTEGER PRIMARY KEY,
    especificacao VARCHAR(20),
    preco DECIMAL(10,2)

);

-- =====================================================
-- TABELA PEDIDO_EXAME
-- =====================================================

CREATE TABLE pedido_exame (

    numero_pedido INTEGER PRIMARY KEY,
    resultado TEXT,
    data_exame DATE,
    valor_pagar DECIMAL(10,2),

    fk_consulta_numero_consulta INTEGER,
    fk_exame_codigo INTEGER,

    CONSTRAINT fk_pedido_consulta
        FOREIGN KEY (fk_consulta_numero_consulta)
        REFERENCES consulta(numero_consulta),

    CONSTRAINT fk_pedido_exame
        FOREIGN KEY (fk_exame_codigo)
        REFERENCES exame(codigo)

);

-- =====================================================
-- TRIGGER
-- Atualiza automaticamente o valor do exame
-- =====================================================

DELIMITER //

CREATE TRIGGER trg_valor_exame

BEFORE INSERT ON pedido_exame

FOR EACH ROW

BEGIN

    DECLARE preco_exame DECIMAL(10,2);

    SELECT preco
    INTO preco_exame
    FROM exame
    WHERE codigo = NEW.fk_exame_codigo;

    SET NEW.valor_pagar = preco_exame;

END//

DELIMITER ;

-- =====================================================
-- PROCEDURE
-- Agendar consulta
-- =====================================================

DELIMITER //

CREATE PROCEDURE agendar_consulta(

    IN p_numero_consulta INTEGER,
    IN p_data_consulta DATE,
    IN p_horario_consulta TIME,
    IN p_cpf VARCHAR(14),
    IN p_crm INTEGER

)

BEGIN

    INSERT INTO consulta (

        numero_consulta,
        data_consulta,
        horario_consulta,
        fk_paciente_cpf,
        fk_medico_crm

    )

    VALUES (

        p_numero_consulta,
        p_data_consulta,
        p_horario_consulta,
        p_cpf,
        p_crm

    );

END//

DELIMITER ;

-- =====================================================
-- CONTROLE DE ACESSO
-- =====================================================

CREATE USER 'recepcao'@'localhost'
IDENTIFIED BY '123456';

GRANT SELECT, INSERT
ON clinica_medica.consulta
TO 'recepcao'@'localhost';

GRANT SELECT
ON clinica_medica.paciente
TO 'recepcao'@'localhost';

FLUSH PRIVILEGES;

-- =====================================================
-- INSERTS DE TESTE
-- =====================================================

INSERT INTO paciente VALUES
('111.111.111-11', 'Arthur Felis', '(13)99999-1111', 101, 'Unimed', 'Premium');

INSERT INTO medico VALUES
(12345, 'Carlos Mendes', 'Cardiologia');

INSERT INTO exame VALUES
(1, 'Hemograma', 150.00);

CALL agendar_consulta(
    1,
    '2026-05-10',
    '14:00:00',
    '111.111.111-11',
    12345
);

INSERT INTO pedido_exame (
    numero_pedido,
    resultado,
    data_exame,
    fk_consulta_numero_consulta,
    fk_exame_codigo
)

VALUES (
    1,
    'Aguardando resultado',
    '2026-05-11',
    1,
    1
);

-- =====================================================
-- CONSULTAS PARA TESTE
-- =====================================================

SELECT * FROM paciente;

SELECT * FROM medico;

SELECT * FROM consulta;

SELECT * FROM exame;

SELECT * FROM pedido_exame;