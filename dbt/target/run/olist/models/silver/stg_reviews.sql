
  create view "neondb"."silver"."stg_reviews__dbt_tmp"
    
    
  as (
    -- Silver: ONE review per order.
-- In the raw data 547 orders have more than one review; we keep the most recent.
with ranked as (
    select
        review_id,
        order_id,
        review_score::int                       as review_score,
        nullif(trim(review_comment_title), '')   as comment_title,
        nullif(trim(review_comment_message), '') as comment_message,
        review_creation_date::timestamp          as created_at,
        review_answer_timestamp::timestamp       as answered_at,
        row_number() over (
            partition by order_id
            order by review_creation_date::timestamp desc,
                     review_answer_timestamp::timestamp desc
        ) as rn
    from "neondb"."raw"."reviews"
)
select
    review_id,
    order_id,
    review_score,
    comment_title,
    comment_message,
    created_at,
    answered_at
from ranked
where rn = 1
  );