with source as (
    /* Importing raw data from the seed file */
    select * from {{ ref('subscriptions_raw') }}
),

renamed as (
    select
        subscription_id,
        account_id,
        subscription_product_line as product_line,
        subscription_status as status,
        
        -- Business quantity (seats, licenses, or units)
        subscription_quantity::int as quantity,
        
        -- Date when the sales team closed the deal
        subscription_deal_close_date::date as deal_closed_at,
        
        -- Subscription lifecycle dates
        subscription_start_date::date as starts_at,
        subscription_end_date::date as ends_at,
        
        /* Financial Cleaning: Handling scientific notation.
           Casting to numeric(18,2) for precise revenue reporting.
        */
        case 
            when abs(subscription_arr_usd::float) < 0.0001 then 0
            else subscription_arr_usd::numeric(18,2)
        end as arr_usd
    from source
)

-- Final staging output for downstream models
select * from renamed