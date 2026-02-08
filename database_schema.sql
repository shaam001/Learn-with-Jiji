-- Create PROFILES table (Linked to Auth)
create table profiles (
  id uuid references auth.users not null primary key,
  full_name text,
  avatar_url text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Create RESOURCES table (For PPTs and Videos)
create table resources (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  type text not null check (type in ('video', 'ppt', 'pdf')),
  description text,
  file_url text not null,
  tags text[], -- Array of keywords for simple search matching
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Create QUERIES table (To log user interaction)
create table queries (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null,
  query_text text not null,
  response_text text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable Row Level Security (RLS)
alter table profiles enable row level security;
alter table resources enable row level security;
alter table queries enable row level security;

-- Create RLS Policies
-- Profiles: Users can see their own profile
create policy "Users can view own profile" on profiles for select using (auth.uid() = id);

-- Resources: Everyone (authenticated) can read resources
create policy "Enable read access for all users" on resources for select using (true);

-- Queries: Users can view their own history
create policy "Users can view own queries" on queries for select using (auth.uid() = user_id);

-- This allows any insert operation (Mocking the backend's ability to log data)
create policy "Allow backend to insert queries" on queries for insert with check (true);

-- 6. Insert Mock Data (So we have something to search immediately)
insert into resources (title, type, description, file_url, tags)
values
  ('Introduction to RAG', 'video', 'Explains Retrieval Augmented Generation', 'https://www.youtube.com/watch?v=T-D1OfcDW1M', ARRAY['rag', 'ai', 'introduction', 'search']),
  ('Advanced Supabase Patterns', 'ppt', 'Deep dive into database patterns', 'https://example.com/slides.ppt', ARRAY['database', 'supabase', 'backend']),
  ('Transformer Models Explained', 'video', 'A visual guide to how Transformers and Attention mechanisms work.', 'https://www.youtube.com/watch?v=sznZ78HquDc', ARRAY['ai', 'nlp', 'transformers', 'deep learning']),
  ('Generative AI Ethics', 'pdf', 'A comprehensive report on the ethical implications of GenAI.', 'https://arxiv.org/pdf/2301.example.pdf', ARRAY['ethics', 'ai', 'policy', 'safety']),
  ('Prompt Engineering 101', 'ppt', 'Techniques for getting the best results from LLMs.', 'https://example.com/prompt-engineering.pptx', ARRAY['prompt engineering', 'llm', 'guide', 'tutorial']);


-- Create a "Test User" (Mock User)
INSERT INTO auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, recovery_sent_at, last_sign_in_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, email_change, email_change_token_new, recovery_token)
VALUES (
    '00000000-0000-0000-0000-000000000000', 
    'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11',
    'authenticated', 
    'authenticated', 
    'test@jiji.com', 
    'check_dashboard_for_password',
    now(), 
    now(), 
    now(), 
    '{"provider":"email","providers":["email"]}', 
    '{}', 
    now(), 
    now(), 
    '', 
    '', 
    '', 
    ''
) ON CONFLICT (id) DO NOTHING;

-- Create the Profile for this User (Required for Foreign Key)
INSERT INTO profiles (id, full_name, avatar_url)
VALUES (
    'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11',
    'Jiji Tester', 
    'https://api.dicebear.com/7.x/avataaars/svg?seed=Jiji'
) ON CONFLICT (id) DO NOTHING;