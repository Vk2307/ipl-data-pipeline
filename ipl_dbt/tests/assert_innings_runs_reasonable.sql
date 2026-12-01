-- एका innings चे runs 300 पेक्षा जास्त असतील तर data मध्ये चूक आहे
-- (IPL चा विक्रम सुमारे 287 आहे; दुप्पट rows च्या चुकीमुळे 572 दिसला होता)
select
    match_id,
    innings,
    sum(total_runs) as innings_runs
from {{ ref('stg_deliveries') }}
group by match_id, innings
having sum(total_runs) > 300