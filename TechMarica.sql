CREATE DATABASE IF NOT EXISTS tech_marica;
USE tech_marica;

CREATE TABLE IF NOT EXISTS Funcionarios (
    id_funcionario INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    area_atuacao VARCHAR(50) NOT NULL,
    situacao CHAR(1) NOT NULL DEFAULT 'A' CHECK (situacao IN ('A', 'I'))
);

CREATE TABLE IF NOT EXISTS Produtos (
    id_produto INT PRIMARY KEY AUTO_INCREMENT,
    codigo_interno VARCHAR(20) UNIQUE NOT NULL,
    nome_comercial VARCHAR(100) UNIQUE NOT NULL,
    responsavel_tecnico VARCHAR(100) NOT NULL,
    custo_producao DECIMAL(10, 2) NOT NULL,
    data_criacao DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE IF NOT EXISTS Maquinas (
    id_maquina INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) UNIQUE NOT NULL,
    localizacao VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS Ordens_Producao (
    id_ordem INT PRIMARY KEY AUTO_INCREMENT,
    id_produto INT NOT NULL,
    id_maquina INT NOT NULL,
    id_funcionario_autorizacao INT NOT NULL,
    data_inicio DATE NOT NULL DEFAULT (CURRENT_DATE),
    data_conclusao DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'EM PRODUÇÃO',
    
    FOREIGN KEY (id_produto) REFERENCES Produtos(id_produto),
    FOREIGN KEY (id_maquina) REFERENCES Maquinas(id_maquina),
    FOREIGN KEY (id_funcionario_autorizacao) REFERENCES Funcionarios(id_funcionario)
);

INSERT INTO Funcionarios (nome, area_atuacao, situacao) VALUES
('Ana Silva', 'Engenharia', 'A'),
('Bruno Mendes', 'Produção', 'A'),
('Carlos Lima', 'Qualidade', 'I'),
('Daniela Ribeiro', 'Desenvolvimento', 'A'),
('Eduardo Costa', 'Produção', 'A');

INSERT INTO Produtos (codigo_interno, nome_comercial, responsavel_tecnico, custo_producao, data_criacao) VALUES
('SENS-001', 'Sensor de Temperatura Ultra', 'Ana Silva', 45.50, '2023-01-15'),
('PLC-005', 'Placa de Circuito Módulo A', 'Ana Silva', 120.90, '2022-05-20'),
('MOD-101', 'Módulo de Comunicação WiFi', 'Daniela Ribeiro', 280.00, '2024-03-01'),
('SENS-002', 'Sensor de Proximidade I2C', 'Bruno Mendes', 30.75, '2023-11-10'),
('CAB-010', 'Cabo de Dados Reforçado', 'Ana Silva', 15.00, '2024-06-25');

INSERT INTO Maquinas ( nome, localizacao) VALUES
('Estação de Teste Funcional 1', 'Setor C - Qualidade'),
('Impressora de Pasta de Solda', 'Setor A - SMD'),
('Forno de Refusão Nível 1', 'Setor A - SMD'),
('Máquina de Corte a Laser', 'Setor D - Componentes'),
('Máquina de Injeção Plástica', 'Setor D - Componentes');

INSERT INTO Ordens_Producao (id_produto, id_maquina, id_funcionario_autorizacao, data_inicio, data_conclusao, status) VALUES
(1, 3, 1, '2024-10-01', '2024-10-05', 'FINALIZADA'),
(3, 2, 4, '2024-10-10', NULL, 'EM PRODUÇÃO'),
(2, 4, 5, '2024-10-15', '2024-10-20', 'FINALIZADA'),
(4, 5, 2, '2024-11-01', NULL, 'EM PRODUÇÃO'),
(5, 1, 2, '2024-11-01', NULL, 'FINALIZADA');

SELECT * FROM Produtos;
SELECT * FROM Maquinas;
SELECT * FROM Funcionarios;
SELECT * FROM Ordens_Producao;

SELECT
    op.id_ordem AS "Ordem",
    p.nome_comercial AS "Produto",
    m.nome AS "Máquina",
    f.nome AS "Autorizado Por",
    op.data_inicio AS "Início",
    op.data_conclusao AS "Conclusão",
    op.status AS "Status"
FROM
    Ordens_Producao op
INNER JOIN Produtos p ON op.id_produto = p.id_produto
INNER JOIN Maquinas m ON op.id_maquina = m.id_maquina
INNER JOIN Funcionarios f ON op.id_funcionario_autorizacao = f.id_funcionario
ORDER BY op.data_inicio DESC;

SELECT nome, area_atuacao FROM Funcionarios WHERE situacao = 'I';

SELECT
    responsavel_tecnico,
    COUNT(id_produto) AS "Total de Produtos"
FROM Produtos
GROUP BY responsavel_tecnico
ORDER BY "Total de Produtos" DESC;

SELECT nome_comercial, custo_producao FROM Produtos WHERE nome_comercial LIKE 'M%';

SELECT
    nome_comercial,
    data_criacao AS "Data de Catálogo",
    YEAR(CURDATE()) - YEAR(data_criacao) AS "Idade do Produto (Anos)"
FROM Produtos
ORDER BY data_criacao;

CREATE VIEW V_Relatorio_Producao_Consolidado AS
SELECT
    op.id_ordem AS Ordem_ID,
    p.codigo_interno AS Codigo_Produto,
    p.nome_comercial AS Nome_Produto,
    p.custo_producao AS Custo_Unitario,
    m.nome AS Nome_Maquina,
    m.localizacao AS Local_Maquina,
    f.nome AS Autorizado_Por,
    op.data_inicio AS Data_Inicio,
    op.data_conclusao AS Data_Conclusao,
    op.status AS Status_Producao,
    -- DATEDIFF calcula a diferença em dias (MySQL)
    DATEDIFF(op.data_conclusao, op.data_inicio) AS Duracao_Dias
FROM
    Ordens_Producao op
INNER JOIN Produtos p ON op.id_produto = p.id_produto
INNER JOIN Maquinas m ON op.id_maquina = m.id_maquina
INNER JOIN Funcionarios f ON op.id_funcionario_autorizacao = f.id_funcionario;

SELECT * FROM V_Relatorio_Producao_Consolidado WHERE Status_Producao = 'EM PRODUÇÃO';

DELIMITER $$
CREATE PROCEDURE RegistrarNovaOrdem (
    IN p_id_produto INT,
    IN p_id_funcionario INT,
    IN p_id_maquina INT
)
BEGIN
    DECLARE v_novo_id INT;
    
    -- Calcula o próximo ID de Ordem (Assumindo que 1000 é o ponto de partida)
    SELECT COALESCE(MAX(id_ordem), 1000) + 1 INTO v_novo_id FROM Ordens_Producao;
    
    INSERT INTO Ordens_Producao (
        id_ordem, id_produto, id_maquina, id_funcionario_autorizacao, data_inicio, status
    ) VALUES (
        v_novo_id, p_id_produto, p_id_maquina, p_id_funcionario, CURDATE(), 'EM PRODUÇÃO'
    );
    
    -- Retorna mensagem de confirmação
    SELECT CONCAT('Sucesso! Nova Ordem de Produção ', v_novo_id, ' registrada em ', CURDATE(), '.') AS Mensagem;
END &&
DELIMITER ;

CALL RegistrarNovaOrdem(5, 105, 52);

DELIMITER //
CREATE TRIGGER trg_AtualizaStatus_UPDATE
BEFORE UPDATE ON Ordens_Producao
FOR EACH ROW
BEGIN
    IF NEW.data_conclusao IS NOT NULL AND OLD.data_conclusao IS NULL AND OLD.status != 'FINALIZADA' THEN
        SET NEW.status = 'FINALIZADA';
    END IF;
END $$
DELIMITER ;

UPDATE Ordens_Producao
SET data_conclusao = CURDATE()
WHERE id_ordem = 1004;

SELECT id_ordem, data_inicio, data_conclusao, status FROM Ordens_Producao WHERE id_ordem = 1004;

DROP DATABASE tech_marica;