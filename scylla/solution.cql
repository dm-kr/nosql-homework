CREATE KEYSPACE IF NOT EXISTS scylla_homework
WITH REPLICATION = {'class': 'SimpleStrategy', 'replication_factor': 1};

USE scylla_homework;

-- В обеих таблицах не указываем порядок сортировки по post_id,
-- так как поле добавлено в ключ только ради обеспечения уникальности записи
CREATE TABLE posts_by_user_ordered_by_ts (
    user_id int,
    created_at timestamp,
    post_id int,
    content text,
    username text,
    PRIMARY KEY (user_id, created_at, post_id)
) WITH CLUSTERING ORDER BY (created_at DESC);


-- Не уверен, как тут лучше поступить с ключом партицирования,
-- если оставить только topic_id, то партиции скорее всего будут слишком большими,
-- а если сделать по дню, то вполне возможно слишком маленькими, смотря какая нагрузка
-- Поэтому добавил post_date для хранения дня поста, так как это будет полезно для 4го запроса
CREATE TABLE posts_by_topic_and_date_ordered_by_ts (
    topic_id int,
    post_date date,
    created_at timestamp,
    post_id int,
    user_id int,
    username text,
    PRIMARY KEY ((topic_id, post_date), created_at, post_id)
) WITH CLUSTERING ORDER BY (created_at DESC);


-- В задании сказано вывести именно дату создания поста, 
-- поэтому использовал toDate, где это сказано
-- В последнем запросе хотел оставить только время, но похоже это невозможно сделать,
-- как я понял, тип timestamp кастится только в date, varchar и text
-- Если это лишнее, можно было просто оставить created_at

-- Запрос 1
SELECT post_id, content, toDate(created_at) AS post_date
FROM posts_by_user_ordered_by_ts
WHERE user_id = 1;


-- Запрос 2
SELECT post_id, content, toDate(created_at) AS post_date, username
FROM posts_by_user_ordered_by_ts
WHERE user_id = 1
LIMIT 1;


-- Запрос 3
SELECT post_id, content, toDate(created_at) AS post_date
FROM posts_by_user_ordered_by_ts
WHERE user_id = 1 AND created_at > '2026-02-01';


-- Запрос 4
SELECT user_id, username, post_id, created_at
FROM posts_by_topic_and_date_ordered_by_ts
WHERE topic_id = 1 AND post_date = '2026-01-01';