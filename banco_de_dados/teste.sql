USE sistema_ingressos;

--docker compose --env-file senhas.env exec db sh -c 'mariadb -u root -p"$MARIADB_ROOT_PASSWORD" -e "USE sistema_ingressos; 
--aqui vcê já pode fazer os testes


INSERT INTO USUARIO (nome_usuario, email_usuario, senha_usuario, tipo_usuario) VALUES
  ('Org Teste',  'org@teste.com',  'hash1', 'organizador'),
  ('Prom Teste', 'prom@teste.com', 'hash2', 'promotor'),
  ('Comp Teste', 'comp@teste.com', 'hash3', 'comprador');

INSERT INTO EVENTO (nome_evento, descr_evento, limite_pessoas, img, data_marcada, data_encerramento, endereco_evento, id_organizador) VALUES
  ('Show Teste', NULL, 100, NULL, '2027-01-15 20:00:00', '2027-01-15 23:00:00', 'Local Teste', 1);

INSERT INTO EVENTO_EQUIPE (id_evento, id_usuario) VALUES
  (1, 2);

INSERT INTO LOTE (id_evento, nome_lote, qntd_total_lote, qntd_disponivel_lote, status_lote) VALUES
  (1, 'Lote 1', 50, 49, 'disponivel');

INSERT INTO TIPO_INGRESSO (id_lote, nome_tipo_ingresso, preco_ingresso) VALUES
  (1, 'Inteira', 50.00);

INSERT INTO INGRESSO (id_usuario, id_tipo_ingresso, preco_pago) VALUES
  (3, 1, 50.00);