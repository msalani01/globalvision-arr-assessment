with monthly_arr as (
    select * from {{ ref('int_monthly_revenue') }}
),

prev_month_data as (
    select
        month_date,
        account_id,
        total_arr as current_arr,
        lag(total_arr) over (partition by account_id order by month_date) as previous_arr,
        -- To identify the very first appearance of an account
        min(month_date) over (partition by account_id) as first_active_month
    from monthly_arr
),

classification as (
    select
        month_date,
        account_id,
        current_arr,
        coalesce(previous_arr, 0) as previous_arr,
        case
            -- New: revenue appears for the first time for an account
            when month_date = first_active_month then 'New'
            
            -- Churn: ARR drops to zero after previously being positive
            -- (Note: In this model, if it's missing from the month, we'll handle that below)
            when current_arr = 0 and previous_arr > 0 then 'Churn'
            
            -- Reactivation: ARR becomes positive again after being zero
            when current_arr > 0 and previous_arr = 0 and month_date > first_active_month then 'Reactivation'
            
            -- Upgrade: ARR increases compared to the previous month
            when current_arr > previous_arr then 'Upgrade'
            
            -- Downgrade: ARR decreases compared to the previous month
            when current_arr < previous_arr and current_arr > 0 then 'Downgrade'
            
            -- No-change: total ARR remains the same
            when current_arr = previous_arr then 'No-change'
            
            else 'Other'
        end as change_category
    from prev_month_data
)

select * from classification