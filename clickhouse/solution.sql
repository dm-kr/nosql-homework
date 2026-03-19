-- Решение заданий по ClickHouse

-- 1. Создание таблицы
CREATE TABLE IF NOT EXISTS server_logs
(
    timestamp DateTime64(3),
    user_id UInt32,
    endpoint String,
    response_time_ms UInt32,
    status_code UInt16 
) ENGINE = MergeTree()
ORDER BY (endpoint, timestamp);

-- 2. Загрузка данных из CSV
-- Подсказка: можно использовать clickhouse-client с параметром --query
-- Пример команды (выполняется в терминале):
-- cat server_logs.csv | clickhouse-client --query="INSERT INTO server_logs FORMAT CSVWithNames"


-- 3. Запрос: Топ-5 самых медленных endpoint'ов (по среднему времени ответа)
SELECT
    endpoint,
    AVG(response_time_ms) AS response_time
FROM server_logs
GROUP BY endpoint
ORDER BY response_time DESC
LIMIT 5;


-- 4. Запрос: Количество запросов по часам за весь период в логах
SELECT
    toHour(timestamp) AS time,
    COUNT(*) AS requests
FROM server_logs
GROUP BY time
ORDER BY time;

-- 5. Запрос: Процент ошибок (status_code >= 400) для каждого endpoint'а
SELECT
    endpoint,
    ROUND(countIf(status_code >= 400) / COUNT(*), 2) AS errors_percentage
FROM server_logs
GROUP BY endpoint
ORDER BY errors_percentage DESC;