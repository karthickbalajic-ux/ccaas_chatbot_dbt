{{
  config(
    materialized = 'table',
    transient = true
  )
}}

select
    session_id,
    customer_id,
    channel,
    to_date(min(message_timestamp))              as session_date,
    min(message_timestamp)                       as session_start_time,
    max(message_timestamp)                       as session_end_time,
    datediff('second', min(message_timestamp), max(message_timestamp)) as duration_seconds,

    -- Aggregated conversation metrics
    count(message_id)                            as total_turns,
    round(avg(sentiment_score), 2)               as avg_sentiment_score,

    -- Deflection flags
    boolor_agg(is_escalated)                     as is_escalated_to_agent,
    not(boolor_agg(is_escalated))                as is_bot_resolved,

    max(ingested_at)                             as last_ingested_at

from {{ ref('stg_chatbot_messages') }}
group by 
    session_id, 
    customer_id, 
    channel