{{
  config(
    materialized = 'incremental',
    unique_key = 'session_id',
    incremental_strategy = 'merge',
    cluster_by = ['session_date']
  )
}}

select
    session_id,
    session_date,
    customer_id,
    channel,
    session_start_time,
    session_end_time,
    duration_seconds,
    total_turns,
    avg_sentiment_score,

    -- Categorize customer sentiment
    case
        when avg_sentiment_score >= 0.20 then 'POSITIVE'
        when avg_sentiment_score <= -0.20 then 'NEGATIVE'
        else 'NEUTRAL'
    end as sentiment_category,

    is_escalated_to_agent,
    is_bot_resolved,
    last_ingested_at,
    current_timestamp() as dbt_updated_at

from {{ ref('int_chatbot_sessions') }}

{% if is_incremental() %}
    -- Lookback buffer: only process records from the last 3 hours to avoid scanning historical partitions
    where last_ingested_at >= (select dateadd(hour, -3, max(last_ingested_at)) from {{ this }})
{% endif %}