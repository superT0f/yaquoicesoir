-- Vue pour les programmes avec score d'importance
CREATE VIEW programme_scores AS
SELECT 
    p.*,
    c.display_name,
    c.icon_url,
    TIMESTAMPDIFF(MINUTE, p.start_time, p.stop_time) as duration_minutes,
    CASE 
        WHEN p.category LIKE '%Film%' THEN 5
        WHEN p.category LIKE '%Série%' THEN 4
        WHEN p.category LIKE '%Documentaire%' THEN 3
        WHEN p.category LIKE '%Sport%' THEN 4
        WHEN p.category LIKE '%Journal%' THEN 1
        ELSE 2
    END as category_weight,
    CASE 
        WHEN TIME(p.start_time) BETWEEN '20:30:00' AND '21:30:00' THEN 3
        WHEN TIME(p.start_time) BETWEEN '21:30:00' AND '22:30:00' THEN 2
        ELSE 0
    END as time_bonus
FROM programmes p
JOIN channels c ON p.channel_id = c.channel_id;