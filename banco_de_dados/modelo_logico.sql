-- =====================================================================
-- Sistema de Compra e Venda de Ingressos para Eventos
-- Banco: MariaDB (InnoDB)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS sistema_ingressos
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sistema_ingressos;

-- 1. Tabela USUARIO
CREATE TABLE USUARIO (
    id_usuario INT AUTO_INCREMENT,
    nome_usuario VARCHAR(120) NOT NULL,
    email_usuario VARCHAR(150) NOT NULL,
    senha_usuario VARCHAR(255) NOT NULL, -- Armazenar hash bcrypt/argon2
    tipo_usuario ENUM('comprador', 'organizador', 'promotor') NOT NULL,

    CONSTRAINT pk_usuario PRIMARY KEY (id_usuario),
    CONSTRAINT unique_usuario_nome UNIQUE (nome_usuario),
    CONSTRAINT unique_usuario_email UNIQUE (email_usuario)
) ENGINE=InnoDB;

-- 2. Tabela EVENTO
CREATE TABLE EVENTO (
    id_evento INT AUTO_INCREMENT,
    nome_evento VARCHAR(150) NOT NULL,
    descr_evento TEXT NULL,
    limite_pessoas INT NOT NULL,
    img VARCHAR(500) NULL,
    data_marcada DATETIME NOT NULL,
    data_encerramento DATETIME NOT NULL,
    endereco_evento VARCHAR(255) NOT NULL,
    id_organizador INT NOT NULL,

    CONSTRAINT pk_evento PRIMARY KEY (id_evento),
    CONSTRAINT unique_evento_nome UNIQUE (nome_evento),
    CONSTRAINT chk_evento_limite CHECK (limite_pessoas > 0),
    CONSTRAINT chk_evento_datas CHECK (data_encerramento > data_marcada),
    CONSTRAINT fk_evento_organizador FOREIGN KEY (id_organizador)
        REFERENCES USUARIO(id_usuario)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 3. Tabela EVENTO_EQUIPE
CREATE TABLE EVENTO_EQUIPE (
    id_evento_equipe INT AUTO_INCREMENT,
    id_evento INT NOT NULL,
    id_usuario INT NULL, -- Permite NULL quando um promotor é excluído

    CONSTRAINT pk_evento_equipe PRIMARY KEY (id_evento_equipe),
    CONSTRAINT unique_evento_usuario UNIQUE (id_evento, id_usuario),
    CONSTRAINT fk_equipe_evento FOREIGN KEY (id_evento)
        REFERENCES EVENTO(id_evento)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_equipe_usuario FOREIGN KEY (id_usuario)
        REFERENCES USUARIO(id_usuario)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 4. Tabela LOTE
CREATE TABLE LOTE (
    id_lote INT AUTO_INCREMENT,
    id_evento INT NOT NULL,
    nome_lote VARCHAR(100) NOT NULL,
    qntd_total_lote INT NOT NULL,
    qntd_disponivel_lote INT NOT NULL,
    status_lote ENUM('disponivel', 'indisponivel') NOT NULL DEFAULT 'disponivel',

    CONSTRAINT pk_lote PRIMARY KEY (id_lote),
    CONSTRAINT unique_evento_nome_lote UNIQUE (id_evento, nome_lote),
    CONSTRAINT chk_lote_qntd_total CHECK (qntd_total_lote > 0),
    CONSTRAINT chk_lote_qntd_disp CHECK (
        qntd_disponivel_lote >= 0 AND qntd_disponivel_lote <= qntd_total_lote
    ),
    CONSTRAINT fk_lote_evento FOREIGN KEY (id_evento)
        REFERENCES EVENTO(id_evento)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 5. Tabela TIPO_INGRESSO
CREATE TABLE TIPO_INGRESSO (
    id_tipo_ingresso INT AUTO_INCREMENT,
    id_lote INT NOT NULL,
    nome_tipo_ingresso VARCHAR(80) NOT NULL,
    preco_ingresso DECIMAL(10, 2) NOT NULL,

    CONSTRAINT pk_tipo_ingresso PRIMARY KEY (id_tipo_ingresso),
    CONSTRAINT unique_lote_tipo_ingresso UNIQUE (id_lote, nome_tipo_ingresso),
    CONSTRAINT chk_tipo_ingresso_preco CHECK (preco_ingresso >= 0.00),
    CONSTRAINT fk_tipo_ingresso_lote FOREIGN KEY (id_lote)
        REFERENCES LOTE(id_lote)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 6. Tabela INGRESSO
CREATE TABLE INGRESSO (
    id_ingresso INT AUTO_INCREMENT,
    id_usuario INT NULL, -- Permite NULL para anonimizar o comprador ao excluir a conta
    id_tipo_ingresso INT NOT NULL,
    preco_pago DECIMAL(10, 2) NOT NULL,

    CONSTRAINT pk_ingresso PRIMARY KEY (id_ingresso),
    CONSTRAINT chk_ingresso_preco_pago CHECK (preco_pago >= 0.00),
    CONSTRAINT fk_ingresso_usuario FOREIGN KEY (id_usuario)
        REFERENCES USUARIO(id_usuario)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT fk_ingresso_tipo FOREIGN KEY (id_tipo_ingresso)
        REFERENCES TIPO_INGRESSO(id_tipo_ingresso)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;