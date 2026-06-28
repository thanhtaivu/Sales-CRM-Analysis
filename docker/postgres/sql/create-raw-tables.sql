CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE IF NOT EXISTS raw.account (
    id text PRIMARY KEY,
    name text,
    account_number text,
    owner_id text,
    type text,
    industry text,
    annual_revenue numeric,
    employee_count integer,
    billing_city text,
    billing_state text,
    billing_country text,
    created_date date,
    is_active boolean
);

CREATE TABLE IF NOT EXISTS raw.contact (
    id text PRIMARY KEY,
    account_id text,
    owner_id text,
    first_name text,
    last_name text,
    email text,
    phone text,
    title text,
    department text,
    lead_source text,
    created_date date,
    is_primary boolean
);

CREATE TABLE IF NOT EXISTS raw.event (
    id text PRIMARY KEY,
    subject text,
    type text,
    owner_id text,
    who_id text,
    what_id text,
    location text,
    start_datetime timestamp,
    end_datetime timestamp,
    is_all_day_event boolean,
    created_date date
);

CREATE TABLE IF NOT EXISTS raw.lead (
    id text PRIMARY KEY,
    first_name text,
    last_name text,
    company text,
    email text,
    phone text,
    status text,
    lead_source text,
    owner_id text,
    created_date date,
    is_converted boolean,
    converted_account_id text,
    converted_contact_id text,
    converted_opportunity_id text
);

CREATE TABLE IF NOT EXISTS raw.opportunity (
    id text PRIMARY KEY,
    name text,
    account_id text,
    owner_id text,
    stage_name text,
    amount numeric,
    probability integer,
    close_date date,
    lead_source text,
    lead_source_id text,
    created_date date
);

CREATE TABLE IF NOT EXISTS raw."order" (
    id text PRIMARY KEY,
    order_number text,
    account_id text,
    opportunity_id text,
    owner_id text,
    status text,
    effective_date date,
    total_amount numeric,
    contract_term_months integer,
    created_date date
);

CREATE TABLE IF NOT EXISTS raw.order_items (
    id text PRIMARY KEY,
    order_id text,
    product_code text,
    product_name text,
    quantity integer,
    unit_price numeric,
    discount_pct numeric,
    line_total numeric,
    service_start_date date
);

CREATE TABLE IF NOT EXISTS raw.tasks (
    id text PRIMARY KEY,
    subject text,
    type text,
    status text,
    priority text,
    owner_id text,
    who_id text,
    what_id text,
    activity_date date,
    is_closed boolean,
    created_date date
);

CREATE TABLE IF NOT EXISTS raw."user" (
    id text PRIMARY KEY,
    first_name text,
    last_name text,
    name text,
    title text,
    role text,
    manager_id text,
    department text,
    email text,
    is_active boolean,
    hire_date date
);
