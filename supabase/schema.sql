-- Статусы продукта: в холодильнике / съеден / выброшен
create type public.product_status as enum ('active', 'eaten', 'wasted');

-- Категории
create table public.categories (
  id bigint generated always as identity primary key,
  name text not null unique,
  icon text not null default 'package',
  default_shelf_days int not null default 7
);

-- Продукты
create table public.products (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  category_id bigint references public.categories(id),
  name text not null,
  quantity numeric not null default 1 check (quantity > 0),
  unit text not null default 'шт',
  price numeric(10,2) check (price >= 0),
  barcode text,
  expiry_date date not null,
  status public.product_status not null default 'active',
  resolved_at timestamptz,
  created_at timestamptz not null default now()
);

-- Индекс для быстрой выборки «мои активные продукты по сроку»
create index products_user_status_expiry_idx
  on public.products (user_id, status, expiry_date);

-- Стартовые категории
insert into public.categories (name, icon, default_shelf_days) values
  ('Молочные продукты', 'milk', 7),
  ('Мясо и птица', 'beef', 3),
  ('Рыба и морепродукты', 'fish', 2),
  ('Овощи', 'carrot', 10),
  ('Фрукты и ягоды', 'apple', 7),
  ('Хлеб и выпечка', 'wheat', 4),
  ('Яйца', 'egg', 21),
  ('Напитки', 'cup-soda', 30),
  ('Заморозка', 'snowflake', 90),
  ('Бакалея и крупы', 'package', 180),
  ('Сладости', 'cookie', 60),
  ('Другое', 'package', 7);
  alter table public.categories enable row level security;
alter table public.products enable row level security;

-- Категории могут читать все вошедшие пользователи
create policy "categories readable by users"
  on public.categories for select to authenticated
  using (true);

-- Продукты: каждый работает только со своими
create policy "users manage own products"
  on public.products for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));