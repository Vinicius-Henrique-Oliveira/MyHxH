CREATE DATABASE MyHxH;

USE MyHxH;

CREATE TABLE usuario (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE comunidade_post (
    id INT PRIMARY KEY AUTO_INCREMENT,
    fk_usuario INT NOT NULL,
    mensagem VARCHAR(250),
    categoria VARCHAR(20) NOT NULL,
    spoiler BOOLEAN NOT NULL DEFAULT FALSE,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chCategoria 
        CHECK (categoria IN('Discussão', 'Teorias', 'Curiosidades', 'Memes')),
    FOREIGN KEY (fk_usuario)
        REFERENCES usuario(id)
);

CREATE TABLE comunidade_imagem (
    id INT PRIMARY KEY AUTO_INCREMENT,
    fk_post INT NOT NULL,
    caminho VARCHAR(250) NOT NULL,
    FOREIGN KEY (fk_post)
        REFERENCES comunidade_post(id)
);

CREATE TABLE pergunta (
    id INT PRIMARY KEY AUTO_INCREMENT,
    enunciado VARCHAR(255) NOT NULL,
    ordem_exibicao INT NOT NULL UNIQUE,
    ativa BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE personagem (
	id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(45) NOT NULL,
    fk_pergunta INT NOT NULL,
    FOREIGN KEY (fk_pergunta)
		REFERENCES pergunta(id)
);

CREATE TABLE arco (
	id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(45) NOT NULL,
    fk_pergunta INT NOT NULL,
    FOREIGN KEY (fk_pergunta)
		REFERENCES pergunta(id)
);

CREATE TABLE trupe_fantasma (
	id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(45) NOT NULL,
    fk_pergunta INT NOT NULL,
    FOREIGN KEY (fk_pergunta)
		REFERENCES pergunta(id)
);

CREATE TABLE resposta (
    id INT PRIMARY KEY AUTO_INCREMENT,
    resposta VARCHAR(45),
    fk_pergunta INT NOT NULL,
    fk_usuario INT NOT NULL,
    respondido_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (fk_usuario)
        REFERENCES usuario(id),
    FOREIGN KEY (fk_pergunta)
        REFERENCES pergunta(id)
);

INSERT INTO personagem (nome, fk_pergunta) VALUES
('Gon', 1),
('Killua', 1),
('Kurapika', 1),
('Netero', 1),
('Hisoka', 1),
('Meruem', 1);

INSERT INTO arco (nome, fk_pergunta) VALUES
('Exame-Hunter', 2),
('Torre-Celestial', 2),
('Yorknew-City', 2),
('Greed-Island', 2),
('Formigas-Quimera', 2),
('Eleição', 2);

INSERT INTO trupe_fantasma (nome, fk_pergunta) VALUES
('Chrollo', 3),
('Feitan', 3),
('Machi', 3),
('Nobunaga', 3),
('Shizuku', 3),
('Phinks', 3);

INSERT INTO pergunta (id, enunciado, ordem_exibicao) VALUES
(1, 'Qual é o seu personagem favorito?', 1),
(2, 'Qual é o seu arco favorito?', 2),
(3, 'Quem é seu integrante favorito da Trupe Fantasma?', 3);

SELECT * FROM usuario;
SELECT * FROM resposta;
SELECT * FROM pergunta;

-- ------------------------------ --
-- TOTAL DE RESPOSTAS REGISTRADAS --

CREATE VIEW respostas AS
SELECT
	TRUNCATE(COUNT(*) / 3, 0) 'Participantes'
FROM resposta;

-- -------------------------------------------------- --
-- TODOS PERSONAGENS DO QUIZ E SEUS RESPECTIVOS VOTOS --

CREATE VIEW personagens AS
SELECT
	p.nome 'personagem', 
    COUNT(r.resposta) 'respostas'
FROM personagem p
LEFT JOIN resposta r
	ON r.resposta = p.nome
GROUP BY p.nome;

-- -------------------------------------------- --
-- TODOS ARCOS DO QUIZ E SEUS RESPECTIVOS VOTOS --

CREATE VIEW arcos AS
SELECT
	a.nome 'arco', 
    COUNT(r.resposta) 'respostas'
FROM arco a
LEFT JOIN resposta r
	ON r.resposta = a.nome
GROUP BY a.nome;

-- ----------------------------------------------- --
-- TODOS MEMBROS DA TRUPE E SEUS RESPECTIVOS VOTOS --

CREATE VIEW trupe AS
SELECT
	t.nome 'personagem', 
    COUNT(r.resposta) 'respostas'
FROM trupe_fantasma t
LEFT JOIN resposta r
	ON r.resposta = t.nome
GROUP BY t.nome;

-- ------------------------------ --
-- PERSONAGEM MAIS VOTADO DO QUIZ --


CREATE VIEW personagem_favorito AS
SELECT
	*
FROM personagens
ORDER BY respostas DESC
LIMIT 1;

-- ------------------------ --
-- ARCO MAIS VOTADO DO QUIZ --


CREATE VIEW arco_favorito AS
SELECT 
	*
FROM arcos
ORDER BY respostas DESC 
LIMIT 1;

-- --------------------------- --
-- MEMBRO MAIS VOTADO DA TRUPE --

CREATE VIEW trupe_favorito AS
SELECT 
	*
FROM trupe
ORDER BY respostas DESC 
LIMIT 1;

-- -------------------------------------- --
-- PORCENTAGEM DE PREFERÊNCIA PERSONAGENS --

CREATE VIEW porcentagem_personagem AS
SELECT 
	TRUNCATE(p.respostas / SUM(per.respostas) * 100, 2) 'porcentagem'
FROM personagem_favorito p
JOIN personagens per
	GROUP BY p.respostas;

-- -------------------------------- --
-- PORCENTAGEM DE PREFERÊNCIA ARCOS --
    
CREATE VIEW porcentagem_arco AS    
SELECT 
	TRUNCATE(a.respostas / SUM(arc.respostas) * 100, 2) 'porcentagem'
FROM arco_favorito a
JOIN arcos arc
	GROUP BY a.respostas;
    
-- -------------------------------- --
-- PORCENTAGEM DE PREFERÊNCIA TRUPE --

CREATE VIEW porcentagem_trupe AS
SELECT 
	TRUNCATE(t.respostas / SUM(tru.respostas) * 100, 2) 'porcentagem'
FROM trupe_favorito t
JOIN trupe tru
	GROUP BY t.respostas;
    
SELECT * FROM usuario;