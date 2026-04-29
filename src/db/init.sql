-- FORÇAR UTF-8
SET NAMES utf8mb4;
SET character_set_client = utf8mb4;
SET character_set_connection = utf8mb4;
SET character_set_results = utf8mb4;

DROP DATABASE IF EXISTS car_maintenance;
CREATE DATABASE car_maintenance
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE car_maintenance;

-- =============================================
-- TABELA DE UTILIZADORES (autenticação)
-- =============================================
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  phone VARCHAR(30),
  role ENUM('user', 'admin') DEFAULT 'user',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- VEÍCULOS (relação 1:N com users)
-- =============================================
CREATE TABLE vehicles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  brand VARCHAR(50) NOT NULL,
  model VARCHAR(50) NOT NULL,
  license_plate VARCHAR(20) NOT NULL UNIQUE,
  year INT,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TIPOS DE SERVIÇO
-- =============================================
CREATE TABLE service_types (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- MECÂNICOS
-- =============================================
CREATE TABLE mechanics (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  specialization VARCHAR(100),
  phone VARCHAR(30),
  email VARCHAR(100) UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- REGISTOS DE MANUTENÇÃO (relação 1:N com vehicles e service_types)
-- =============================================
CREATE TABLE service_records (
  id INT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id INT NOT NULL,
  service_type_id INT NOT NULL,
  service_date DATE NOT NULL,
  mileage_km INT NOT NULL,
  cost DECIMAL(10,2) NOT NULL,
  notes TEXT,
  FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE,
  FOREIGN KEY (service_type_id) REFERENCES service_types(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- DADOS INICIAIS
-- =============================================

-- USERS (30 registos) - password para todos: "password123"
-- Hash bcrypt de "password123": $2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO
INSERT INTO users (name, email, password, phone, role) VALUES
  ('Admin', 'admin@carmaintenance.pt', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000000', 'admin'),
  ('Gonçalo Azevedo', 'goncalo@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000001', 'user'),
  ('Maria Santos', 'maria.santos@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000002', 'user'),
  ('João Pereira', 'joao.pereira@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000003', 'user'),
  ('Ana Silva', 'ana.silva@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000004', 'user'),
  ('Pedro Costa', 'pedro.costa@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000005', 'user'),
  ('Sofia Martins', 'sofia.martins@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000006', 'user'),
  ('Rui Oliveira', 'rui.oliveira@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000007', 'user'),
  ('Inês Ferreira', 'ines.ferreira@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000008', 'user'),
  ('Tiago Rodrigues', 'tiago.rodrigues@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000009', 'user'),
  ('Catarina Almeida', 'catarina.almeida@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000010', 'user'),
  ('Miguel Sousa', 'miguel.sousa@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000011', 'user'),
  ('Beatriz Gomes', 'beatriz.gomes@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000012', 'user'),
  ('André Fernandes', 'andre.fernandes@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000013', 'user'),
  ('Mariana Lopes', 'mariana.lopes@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000014', 'user'),
  ('Diogo Ribeiro', 'diogo.ribeiro@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000015', 'user'),
  ('Carolina Carvalho', 'carolina.carvalho@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000016', 'user'),
  ('Bruno Pinto', 'bruno.pinto@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000017', 'user'),
  ('Marta Teixeira', 'marta.teixeira@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000018', 'user'),
  ('Ricardo Moreira', 'ricardo.moreira@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000019', 'user'),
  ('Leonor Correia', 'leonor.correia@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000020', 'user'),
  ('Hugo Mendes', 'hugo.mendes@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000021', 'user'),
  ('Francisca Nunes', 'francisca.nunes@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000022', 'user'),
  ('Fábio Cardoso', 'fabio.cardoso@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000023', 'user'),
  ('Matilde Araújo', 'matilde.araujo@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000024', 'user'),
  ('Nuno Machado', 'nuno.machado@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000025', 'user'),
  ('Rita Marques', 'rita.marques@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000026', 'user'),
  ('Vasco Cunha', 'vasco.cunha@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000027', 'user'),
  ('Alice Campos', 'alice.campos@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000028', 'user'),
  ('Simão Rocha', 'simao.rocha@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000029', 'user'),
  ('Diana Barbosa', 'diana.barbosa@example.com', '$2a$10$gTqI.4wnymbGspXOUKpVEu5S1URkehploWWMQnwTTIPMUyq1OlqUO', '+351910000030', 'user');

-- VEHICLES (30 registos) - user_id começa em 2 pois 1 é admin
INSERT INTO vehicles (user_id, brand, model, license_plate, year) VALUES
  (2, 'Volkswagen', 'Golf 7', 'AA-00-AA', 2016),
  (2, 'Toyota', 'Yaris', 'AB-11-CD', 2018),
  (3, 'Renault', 'Clio', 'EF-22-GH', 2015),
  (3, 'Peugeot', '308', 'IJ-33-KL', 2019),
  (4, 'BMW', '320d', 'MN-44-OP', 2014),
  (5, 'Mercedes', 'Classe A', 'QR-55-ST', 2020),
  (6, 'Audi', 'A3', 'UV-66-WX', 2017),
  (7, 'Ford', 'Focus', 'YZ-77-AB', 2016),
  (8, 'Opel', 'Corsa', 'CD-88-EF', 2019),
  (9, 'Seat', 'Ibiza', 'GH-99-IJ', 2018),
  (10, 'Skoda', 'Octavia', 'KL-00-MN', 2021),
  (11, 'Fiat', '500', 'OP-11-QR', 2020),
  (12, 'Citroën', 'C3', 'ST-22-UV', 2017),
  (13, 'Nissan', 'Qashqai', 'WX-33-YZ', 2019),
  (14, 'Honda', 'Civic', 'AB-44-CD', 2016),
  (15, 'Mazda', 'CX-5', 'EF-55-GH', 2021),
  (16, 'Hyundai', 'i30', 'IJ-66-KL', 2018),
  (17, 'Kia', 'Ceed', 'MN-77-OP', 2020),
  (18, 'Volvo', 'V40', 'QR-88-ST', 2017),
  (19, 'Mini', 'Cooper', 'UV-99-WX', 2019),
  (20, 'Dacia', 'Sandero', 'YZ-10-AB', 2022),
  (21, 'Jeep', 'Renegade', 'CD-21-EF', 2020),
  (22, 'Tesla', 'Model 3', 'GH-32-IJ', 2023),
  (23, 'Porsche', 'Cayenne', 'KL-43-MN', 2021),
  (24, 'Land Rover', 'Evoque', 'OP-54-QR', 2019),
  (25, 'Jaguar', 'XE', 'ST-65-UV', 2018),
  (26, 'Alfa Romeo', 'Giulia', 'WX-76-YZ', 2020),
  (27, 'Lexus', 'UX', 'AB-87-CD', 2022),
  (28, 'Toyota', 'Corolla', 'EF-98-GH', 2021),
  (29, 'Volkswagen', 'Polo', 'IJ-09-KL', 2023);

-- SERVICE TYPES (30 registos)
INSERT INTO service_types (name, description) VALUES
  ('Mudança de óleo', 'Substituição de óleo de motor e filtro'),
  ('Troca de pneus', 'Troca de pneus de verão/inverno'),
  ('Revisão geral', 'Revisão periódica com check-up completo'),
  ('Substituição de travões', 'Pastilhas e/ou discos de travão'),
  ('Embraiagem', 'Substituição de kit de embraiagem'),
  ('Inspeção periódica', 'Inspeção obrigatória ao veículo'),
  ('Alinhamento de direção', 'Alinhamento e calibração da direção'),
  ('Balanceamento de rodas', 'Balanceamento das quatro rodas'),
  ('Troca de bateria', 'Substituição da bateria do veículo'),
  ('Substituição de correia', 'Correia de distribuição ou acessórios'),
  ('Ar condicionado', 'Recarga e manutenção do AC'),
  ('Troca de filtro de ar', 'Substituição do filtro de ar do motor'),
  ('Troca de filtro de habitáculo', 'Filtro de ar do habitáculo'),
  ('Substituição de velas', 'Velas de ignição'),
  ('Troca de amortecedores', 'Substituição de amortecedores'),
  ('Reparação de escape', 'Reparação ou substituição do sistema de escape'),
  ('Troca de embraiagem', 'Kit completo de embraiagem'),
  ('Diagnóstico eletrónico', 'Leitura de códigos de erro'),
  ('Reparação de motor', 'Reparação geral do motor'),
  ('Troca de radiador', 'Substituição do radiador'),
  ('Substituição de bomba de água', 'Bomba de água do sistema de arrefecimento'),
  ('Troca de líquido de travões', 'Substituição do fluido de travões'),
  ('Troca de líquido de direção', 'Fluido da direção assistida'),
  ('Polimento de faróis', 'Restauro e polimento dos faróis'),
  ('Reparação de vidros', 'Reparação de fissuras no para-brisas'),
  ('Substituição de para-brisas', 'Troca completa do para-brisas'),
  ('Pintura e chapa', 'Reparação de carroçaria e pintura'),
  ('Lavagem completa', 'Lavagem interior e exterior'),
  ('Impermeabilização', 'Tratamento de proteção da pintura'),
  ('Troca de sensor de estacionamento', 'Substituição de sensores de estacionamento');

-- MECHANICS (30 registos)
INSERT INTO mechanics (name, specialization, phone, email) VALUES
  ('Carlos Ferreira', 'Motor e Transmissão', '+351920000001', 'carlos.ferreira@oficina.pt'),
  ('António Silva', 'Eletricidade Auto', '+351920000002', 'antonio.silva@oficina.pt'),
  ('Manuel Costa', 'Suspensão e Direção', '+351920000003', 'manuel.costa@oficina.pt'),
  ('José Santos', 'Travões e Segurança', '+351920000004', 'jose.santos@oficina.pt'),
  ('Paulo Oliveira', 'Ar Condicionado', '+351920000005', 'paulo.oliveira@oficina.pt'),
  ('Rui Pereira', 'Diagnóstico Eletrónico', '+351920000006', 'rui.pereira@oficina.pt'),
  ('Fernando Martins', 'Mecânica Geral', '+351920000007', 'fernando.martins@oficina.pt'),
  ('Jorge Almeida', 'Injeção e Combustível', '+351920000008', 'jorge.almeida@oficina.pt'),
  ('Luís Rodrigues', 'Pneus e Alinhamento', '+351920000009', 'luis.rodrigues@oficina.pt'),
  ('Miguel Sousa', 'Carroçaria e Pintura', '+351920000010', 'miguel.sousa@oficina.pt'),
  ('André Gomes', 'Motor Diesel', '+351920000011', 'andre.gomes@oficina.pt'),
  ('Pedro Fernandes', 'Caixas Automáticas', '+351920000012', 'pedro.fernandes@oficina.pt'),
  ('Tiago Lopes', 'Híbridos e Elétricos', '+351920000013', 'tiago.lopes@oficina.pt'),
  ('Bruno Ribeiro', 'Escape e Emissões', '+351920000014', 'bruno.ribeiro@oficina.pt'),
  ('Ricardo Carvalho', 'Mecânica Geral', '+351920000015', 'ricardo.carvalho@oficina.pt'),
  ('Hugo Pinto', 'Eletricidade Auto', '+351920000016', 'hugo.pinto@oficina.pt'),
  ('Nuno Teixeira', 'Motor e Transmissão', '+351920000017', 'nuno.teixeira@oficina.pt'),
  ('Vítor Moreira', 'Suspensão e Direção', '+351920000018', 'vitor.moreira@oficina.pt'),
  ('Sérgio Correia', 'Travões e Segurança', '+351920000019', 'sergio.correia@oficina.pt'),
  ('Marco Mendes', 'Diagnóstico Eletrónico', '+351920000020', 'marco.mendes@oficina.pt'),
  ('Filipe Nunes', 'Ar Condicionado', '+351920000021', 'filipe.nunes@oficina.pt'),
  ('Daniel Cardoso', 'Pneus e Alinhamento', '+351920000022', 'daniel.cardoso@oficina.pt'),
  ('Hélder Araújo', 'Injeção e Combustível', '+351920000023', 'helder.araujo@oficina.pt'),
  ('Joaquim Machado', 'Mecânica Geral', '+351920000024', 'joaquim.machado@oficina.pt'),
  ('Alexandre Marques', 'Motor Diesel', '+351920000025', 'alexandre.marques@oficina.pt'),
  ('Gonçalo Cunha', 'Caixas Automáticas', '+351920000026', 'goncalo.cunha@oficina.pt'),
  ('Rafael Campos', 'Híbridos e Elétricos', '+351920000027', 'rafael.campos@oficina.pt'),
  ('Diogo Rocha', 'Carroçaria e Pintura', '+351920000028', 'diogo.rocha@oficina.pt'),
  ('Fábio Barbosa', 'Escape e Emissões', '+351920000029', 'fabio.barbosa@oficina.pt'),
  ('Simão Reis', 'Eletricidade Auto', '+351920000030', 'simao.reis@oficina.pt');

-- SERVICE RECORDS (35 registos)
INSERT INTO service_records (vehicle_id, service_type_id, service_date, mileage_km, cost, notes) VALUES
  (1, 1, '2024-01-15', 120000, 89.90, 'Óleo 5W30 + filtro'),
  (1, 3, '2024-01-15', 120000, 150.00, 'Revisão anual'),
  (1, 2, '2023-11-10', 115000, 320.00, 'Troca de 4 pneus'),
  (1, 6, '2023-09-05', 112000, 30.00, 'Inspeção sem anomalias'),
  (2, 1, '2024-02-20', 60000, 79.00, 'Mudança de óleo e filtro de ar'),
  (2, 4, '2023-08-12', 55000, 210.00, 'Pastilhas dianteiras'),
  (3, 1, '2024-03-01', 90000, 85.50, 'Óleo e filtro'),
  (3, 6, '2023-03-01', 85000, 30.00, 'Inspeção com observação nos pneus'),
  (3, 2, '2023-04-10', 86000, 280.00, 'Troca de 4 pneus'),
  (4, 3, '2024-04-18', 40000, 140.00, 'Revisão com substituição de filtros'),
  (4, 1, '2023-10-10', 35000, 75.00, 'Mudança de óleo'),
  (5, 5, '2024-05-20', 180000, 750.00, 'Substituição completa da embraiagem'),
  (5, 1, '2024-01-10', 175000, 95.00, 'Óleo e filtro'),
  (5, 4, '2023-12-01', 170000, 260.00, 'Pastilhas e discos dianteiros'),
  (5, 6, '2023-11-15', 168000, 35.00, 'Inspeção sem anomalias'),
  (6, 1, '2024-06-01', 25000, 120.00, 'Primeira mudança de óleo'),
  (6, 11, '2024-05-15', 24000, 85.00, 'Recarga de AC'),
  (7, 3, '2024-03-20', 45000, 180.00, 'Revisão dos 45.000 km'),
  (7, 9, '2024-02-10', 43000, 150.00, 'Bateria nova'),
  (8, 2, '2024-04-05', 52000, 340.00, 'Pneus novos Continental'),
  (9, 1, '2024-05-22', 38000, 95.00, 'Óleo sintético'),
  (9, 7, '2024-05-22', 38000, 45.00, 'Alinhamento incluído'),
  (10, 6, '2024-01-30', 15000, 30.00, 'Primeira inspeção'),
  (11, 1, '2024-06-10', 62000, 88.00, 'Óleo e filtro'),
  (12, 4, '2024-04-12', 78000, 290.00, 'Travões completos'),
  (13, 10, '2024-02-28', 95000, 450.00, 'Correia de distribuição'),
  (14, 3, '2024-03-15', 32000, 160.00, 'Revisão standard'),
  (15, 1, '2024-05-08', 55000, 82.00, 'Mudança de óleo'),
  (16, 11, '2024-06-01', 28000, 95.00, 'AC com gás R1234yf'),
  (17, 15, '2024-01-20', 88000, 520.00, 'Amortecedores traseiros'),
  (18, 1, '2024-04-25', 42000, 110.00, 'Óleo Mini Original'),
  (19, 6, '2024-05-30', 18000, 30.00, 'Inspeção aprovada'),
  (20, 2, '2024-03-08', 35000, 380.00, 'Pneus all-season'),
  (21, 18, '2024-06-05', 22000, 50.00, 'Diagnóstico de rotina'),
  (22, 3, '2024-02-14', 48000, 350.00, 'Revisão Porsche');
