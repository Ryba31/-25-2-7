-- =========================================================================
-- ЧАСТЬ 1: ПОДГОТОВКА БАЗЫ
-- =========================================================================

-- Удаляем старые таблицы, если они есть
DROP TABLE IF EXISTS mail_acceptance CASCADE;
DROP TABLE IF EXISTS post_offices CASCADE;
DROP TABLE IF EXISTS new_office_table CASCADE;

-- Создание таблицы почтовых отделений
CREATE TABLE post_offices (
    office_code INTEGER PRIMARY KEY,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    district VARCHAR(100),
    postal_index VARCHAR(10) NOT NULL,
    phone VARCHAR(20)
);
-- Создание таблицы принятой корреспонденции
CREATE TABLE mail_acceptance (
    office_code INTEGER NOT NULL,
    tracking_number VARCHAR(50) NOT NULL,
    acceptance_datetime TIMESTAMP NOT NULL,
    declared_value NUMERIC(10, 2) NOT NULL,
    total_cost NUMERIC(10, 2) NOT NULL,
    is_paid BOOLEAN NOT NULL DEFAULT FALSE,
    dispatch_datetime TIMESTAMP,
    PRIMARY KEY (office_code, tracking_number, acceptance_datetime),
    CONSTRAINT fk_post_office
        FOREIGN KEY (office_code)
        REFERENCES post_offices(office_code)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
-- Заполнение таблицы отделений
INSERT INTO post_offices (office_code, address, city, district, postal_index, phone) VALUES
(1, 'ул. Ленина, д. 10', 'Москва', 'Центральный', '101000', '+7(495)111-22-33'),
(2, 'пр. Мира, д. 25', 'Москва', 'Северный', '127000', '+7(495)222-33-44'),
(3, 'ул. Гагарина, д. 5', 'Санкт-Петербург', 'Невский', '190000', '+7(812)333-44-55'),
(4, 'ул. Пушкина, д. 12', 'Казань', 'Вахитовский', '420000', '+7(843)444-55-66'),
(5, 'ул. Советская, д. 8', 'Новосибирск', 'Центральный', '630000', '+7(383)555-66-77'),
(6, 'ул. Мира, д. 3', 'Екатеринбург', 'Ленинский', '620000', '+7(343)666-77-88'),
(7, 'ул. Кирова, д. 15', 'Нижний Новгород', 'Нижегородский', '603000', '+7(831)777-88-99'),
(8, 'ул. Садовая, д. 20', 'Самара', 'Октябрьский', '443000', '+7(846)888-99-00'),
(9, 'ул. Гоголя, д. 7', 'Омск', 'Центральный', '644000', '+7(3812)999-00-11'),
(10, 'ул. Чехова, д. 2', 'Ростов-на-Дону', 'Кировский', '344000', '+7(863)000-11-22');

-- Заполнение таблицы корреспонденции (через безопасную функцию to_timestamp)
INSERT INTO mail_acceptance (office_code, tracking_number, acceptance_datetime, declared_value, total_cost, is_paid, dispatch_datetime) VALUES
(1, 'TRK001', to_timestamp('2026-11-20 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 1000.00, 250.00, TRUE, to_timestamp('2026-11-20 15:00:00', 'YYYY-MM-DD HH24:MI:SS')),
(2, 'TRK002', to_timestamp('2026-11-20 11:30:00', 'YYYY-MM-DD HH24:MI:SS'), 500.00, 150.00, FALSE, NULL),
(3, 'TRK003', to_timestamp('2026-11-20 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), 2500.00, 400.00, TRUE, to_timestamp('2026-11-21 09:00:00', 'YYYY-MM-DD HH24:MI:SS')),
(4, 'TRK004', to_timestamp('2026-11-20 13:15:00', 'YYYY-MM-DD HH24:MI:SS'), 750.00, 200.00, TRUE, to_timestamp('2026-11-21 10:00:00', 'YYYY-MM-DD HH24:MI:SS')),
(5, 'TRK005', to_timestamp('2026-11-20 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), 1200.00, 300.00, FALSE, NULL),
(6, 'TRK006', to_timestamp('2026-11-20 15:30:00', 'YYYY-MM-DD HH24:MI:SS'), 300.00, 100.00, TRUE, to_timestamp('2026-11-21 11:00:00', 'YYYY-MM-DD HH24:MI:SS')),
(7, 'TRK007', to_timestamp('2026-11-20 16:45:00', 'YYYY-MM-DD HH24:MI:SS'), 5000.00, 800.00, TRUE, to_timestamp('2026-11-22 12:00:00', 'YYYY-MM-DD HH24:MI:SS')),
(8, 'TRK008', to_timestamp('2026-11-20 17:20:00', 'YYYY-MM-DD HH24:MI:SS'), 200.00, 80.00, FALSE, NULL),
(9, 'TRK009', to_timestamp('2026-11-20 18:00:00', 'YYYY-MM-DD HH24:MI:SS'), 1500.00, 350.00, TRUE, to_timestamp('2026-11-22 14:00:00', 'YYYY-MM-DD HH24:MI:SS')),
(10, 'TRK010', to_timestamp('2026-11-20 19:10:00', 'YYYY-MM-DD HH24:MI:SS'), 800.00, 220.00, TRUE, to_timestamp('2026-11-23 09:00:00', 'YYYY-MM-DD HH24:MI:SS'));


-- =========================================================================
-- ЧАСТЬ 2: РЕШЕНИЕ 23 ВАРИАНТА
12:49
-- =========================================================================

-- 1. Выбрать почтовые отделения, в которых присутствуют факты неоплаты корреспонденции с объявленной ценностью.
SELECT DISTINCT po.office_code, po.city, po.address
FROM post_offices po
JOIN mail_acceptance m ON po.office_code = m.office_code
WHERE m.is_paid = FALSE 
  AND m.declared_value > 0;
  -- 2. Выбрать трек-номера отправлений, итоговая стоимость которых более чем в два раза превышает объявленную ценность.
SELECT tracking_number, total_cost, declared_value
FROM mail_acceptance
WHERE total_cost > (declared_value * 2);

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием трек-номеров и даты отправки корреспонденции.
CREATE TABLE new_office_table AS
SELECT DISTINCT po.office_code, po.city, po.address, m.tracking_number, m.dispatch_datetime
FROM post_offices po
JOIN mail_acceptance m ON po.office_code = m.office_code
WHERE m.is_paid = FALSE 
  AND m.declared_value > 0;

-- 4. Добавить в таблицу отделения, осуществлявшие прием корреспонденции в осенний период.
INSERT INTO new_office_table (office_code, city, address, tracking_number, dispatch_datetime)
SELECT DISTINCT po.office_code, po.city, po.address, m.tracking_number, m.acceptance_datetime
FROM post_offices po
JOIN mail_acceptance m ON po.office_code = m.office_code
WHERE EXTRACT(MONTH FROM m.acceptance_datetime) IN (9, 10, 11);

-- 5. В созданной таблице всем почтовым отделениям с индексом, начинающимся на 115, добавить в адрес «г. Москва».
UPDATE new_office_table nt
SET address = 'г. Москва, ' || nt.address
FROM post_offices po
WHERE nt.office_code = po.office_code 
  AND po.postal_index LIKE '115%';

-- 6. Удалить из созданной таблицы все отделения, в которых трек-номера сообщений содержат какие-либо символы, кроме цифр.
DELETE FROM new_office_table
WHERE tracking_number !~ '^[0-9]+$';

-- 7. Посчитать количество принятых посылок в будни после 18:00 в каждом городе для каждого отделения.
SELECT po.city, po.office_code, COUNT(m.tracking_number) AS count_packages
FROM post_offices po
JOIN mail_acceptance m ON po.office_code = m.office_code
WHERE EXTRACT(ISODOW FROM m.acceptance_datetime) BETWEEN 1 AND 5 
  AND EXTRACT(HOUR FROM m.acceptance_datetime) > 18
GROUP BY po.city, po.office_code;
-- Заполнение таблицы корреспонденции (безопасный метод через INTERVAL)
INSERT INTO mail_acceptance (office_code, tracking_number, acceptance_datetime, declared_value, total_cost, is_paid, dispatch_datetime) VALUES
(1, 'TRK001', '2026-11-20'::timestamp + interval '10 hours', 1000.00, 250.00, TRUE, '2026-11-20'::timestamp + interval '15 hours'),
(2, 'TRK002', '2026-11-20'::timestamp + interval '11 hours 30 minutes', 500.00, 150.00, FALSE, NULL),
(3, 'TRK003', '2026-11-20'::timestamp + interval '12 hours', 2500.00, 400.00, TRUE, '2026-11-21'::timestamp + interval '9 hours'),
(4, 'TRK004', '2026-11-20'::timestamp + interval '13 hours 15 minutes', 750.00, 200.00, TRUE, '2026-11-21'::timestamp + interval '10 hours'),
(5, 'TRK005', '2026-11-20'::timestamp + interval '14 hours', 1200.00, 300.00, FALSE, NULL),
(6, 'TRK006', '2026-11-20'::timestamp + interval '15 hours 30 minutes', 300.00, 100.00, TRUE, '2026-11-21'::timestamp + interval '11 hours'),
(7, 'TRK007', '2026-11-20'::timestamp + interval '16 hours 45 minutes', 5000.00, 800.00, TRUE, '2026-11-22'::timestamp + interval '12 hours'),
(8, 'TRK008', '2026-11-20'::timestamp + interval '17 hours 20 minutes', 200.00, 80.00, FALSE, NULL),
(9, 'TRK009', '2026-11-20'::timestamp + interval '18 hours', 1500.00, 350.00, TRUE, '2026-11-22'::timestamp + interval '14 hours'),
(10, 'TRK010', '2026-11-20'::timestamp + interval '19 hours 10 minutes', 800.00, 220.00, TRUE, '2026-11-23'::timestamp + interval '9 hours');
