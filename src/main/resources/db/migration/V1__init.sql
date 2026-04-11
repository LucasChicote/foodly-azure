CREATE TABLE usuarios (
                          id     BIGSERIAL PRIMARY KEY,
                          nome   VARCHAR(100)  NOT NULL,
                          email  VARCHAR(100)  NOT NULL UNIQUE,
                          senha  VARCHAR(255)  NOT NULL,
                          role   VARCHAR(30)   NOT NULL,
                          cep    VARCHAR(9),
                          rua    VARCHAR(150),
                          bairro VARCHAR(100)
);

CREATE TABLE categorias (
                            id   BIGSERIAL PRIMARY KEY,
                            nome VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE restaurantes (
                              id         BIGSERIAL PRIMARY KEY,
                              nome       VARCHAR(100) NOT NULL,
                              descricao  VARCHAR(255),
                              categoria  VARCHAR(100),
                              imagem_url VARCHAR(500),
                              dono_id    BIGINT NOT NULL,
                              CONSTRAINT fk_restaurante_dono FOREIGN KEY (dono_id) REFERENCES usuarios(id)
);

CREATE TABLE produtos (
                          id             BIGSERIAL PRIMARY KEY,
                          nome           VARCHAR(100)   NOT NULL,
                          descricao      VARCHAR(255),
                          preco          NUMERIC(10, 2) NOT NULL,
                          imagem_url     VARCHAR(500),
                          categoria_id   BIGINT NOT NULL,
                          restaurante_id BIGINT NOT NULL,
                          CONSTRAINT fk_produto_categoria   FOREIGN KEY (categoria_id)   REFERENCES categorias(id),
                          CONSTRAINT fk_produto_restaurante FOREIGN KEY (restaurante_id) REFERENCES restaurantes(id)
);

CREATE TABLE pedidos (
                         id             BIGSERIAL PRIMARY KEY,
                         cliente_id     BIGINT         NOT NULL,
                         restaurante_id BIGINT         NOT NULL,
                         total          NUMERIC(10, 2) NOT NULL,
                         status         VARCHAR(30)    NOT NULL,
                         criado_em      TIMESTAMP      NOT NULL,
                         CONSTRAINT fk_pedido_cliente     FOREIGN KEY (cliente_id)     REFERENCES usuarios(id),
                         CONSTRAINT fk_pedido_restaurante FOREIGN KEY (restaurante_id) REFERENCES restaurantes(id)
);

CREATE TABLE itens_pedido (
                              id             BIGSERIAL PRIMARY KEY,
                              pedido_id      BIGINT         NOT NULL,
                              produto_id     BIGINT         NOT NULL,
                              quantidade     INTEGER        NOT NULL,
                              preco_unitario NUMERIC(10, 2) NOT NULL,
                              CONSTRAINT fk_item_pedido  FOREIGN KEY (pedido_id)  REFERENCES pedidos(id),
                              CONSTRAINT fk_item_produto FOREIGN KEY (produto_id) REFERENCES produtos(id)
);