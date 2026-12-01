{{
  config(
    materialized = 'view'
  )
}}

select
    -- Session-level metadata
    payload:session_id::string                   as session_id,
    payload:customer_id::string                  as customer_id,
    payload:channel::string                      as channel,
    payload:conversation_start_time::timestamp   as conversation_start_time,

    -- Flattened message-level details
    msg.value:message_id::string                 as message_id,
    msg.value:sender::string                     as sender_type,
    msg.value:intent_name::string                as intent_name,
    msg.value:confidence_score::float            as confidence_score,
    msg.value:sentiment_score::float             as sentiment_score,
    msg.value:is_escalated::boolean              as is_escalated,
    msg.value:timestamp::timestamp               as message_timestamp,

    -- Ingestion audit tracking
    file_name,
    load_at                                      as ingested_at

from {{ source('chatbot_raw', 'raw_chatbot_logs') }},
lateral flatten(input => payload:messages) msg