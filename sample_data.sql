-- Sample event log and transaction data for analytics queries

CREATE TABLE IF NOT EXISTS events (
  id          SERIAL PRIMARY KEY,
  user_id     INT         NOT NULL,
  event_type  TEXT        NOT NULL,  -- signup, login, purchase, etc.
  properties  JSONB,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS transactions (
  id           SERIAL PRIMARY KEY,
  user_id      INT          NOT NULL,
  category     TEXT         NOT NULL,
  amount_cents BIGINT       NOT NULL,
  created_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- Events: signup cohort Jan 2025
INSERT INTO events (user_id, event_type, occurred_at) VALUES
  (1, 'signup',   '2025-01-03 09:00:00'),
  (2, 'signup',   '2025-01-10 11:00:00'),
  (3, 'signup',   '2025-01-15 14:00:00'),
  (1, 'login',    '2025-01-04 09:30:00'),
  (1, 'purchase', '2025-01-05 10:00:00'),
  (1, 'login',    '2025-02-02 09:00:00'),
  (2, 'login',    '2025-02-05 10:00:00'),
  (1, 'purchase', '2025-03-01 12:00:00'),
  (3, 'login',    '2025-04-10 08:00:00');

-- Transactions for moving average queries
INSERT INTO transactions (user_id, category, amount_cents, created_at) VALUES
  (1, 'SaaS',     9900, '2025-11-01'),
  (2, 'SaaS',     9900, '2025-11-02'),
  (3, 'Hardware', 45000, '2025-11-05'),
  (1, 'SaaS',     9900, '2025-11-08'),
  (2, 'Services', 15000, '2025-11-10'),
  (1, 'SaaS',     9900, '2025-11-15'),
  (3, 'SaaS',     9900, '2025-12-01'),
  (2, 'Hardware', 32000, '2025-12-03'),
  (1, 'SaaS',     9900, '2025-12-08');
