-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create enum types
CREATE TYPE ebook_status AS ENUM ('draft', 'published');
CREATE TYPE subscription_plan AS ENUM ('starter', 'basic', 'pro', 'business');
CREATE TYPE subscription_status AS ENUM ('active', 'canceled', 'past_due');
CREATE TYPE order_status AS ENUM ('pending', 'completed', 'failed', 'refunded');

-- ========================================
-- EBOOKS TABLE
-- ========================================
CREATE TABLE ebooks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  slug TEXT UNIQUE NOT NULL,
  status ebook_status DEFAULT 'draft',
  price_cents INTEGER NOT NULL DEFAULT 0,
  cover_image_url TEXT,
  total_chapters INTEGER DEFAULT 0,
  total_words INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  published_at TIMESTAMP WITH TIME ZONE
);

-- Index for faster queries
CREATE INDEX idx_ebooks_user_id ON ebooks(user_id);
CREATE INDEX idx_ebooks_slug ON ebooks(slug);
CREATE INDEX idx_ebooks_status ON ebooks(status);

-- ========================================
-- CHAPTERS TABLE
-- ========================================
CREATE TABLE chapters (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  ebook_id UUID NOT NULL REFERENCES ebooks(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content TEXT NOT NULL DEFAULT '',
  position INTEGER NOT NULL,
  word_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index for faster queries
CREATE INDEX idx_chapters_ebook_id ON chapters(ebook_id);
CREATE INDEX idx_chapters_position ON chapters(ebook_id, position);

-- ========================================
-- EBOOK ASSETS TABLE (PDFs, covers, etc.)
-- ========================================
CREATE TABLE ebook_assets (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  ebook_id UUID NOT NULL REFERENCES ebooks(id) ON DELETE CASCADE,
  type TEXT NOT NULL, -- 'pdf', 'cover'
  file_url TEXT NOT NULL,
  storage_key TEXT NOT NULL,
  file_size INTEGER,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index for faster queries
CREATE INDEX idx_ebook_assets_ebook_id ON ebook_assets(ebook_id);
CREATE INDEX idx_ebook_assets_type ON ebook_assets(type);

-- ========================================
-- SUBSCRIPTIONS TABLE
-- ========================================
CREATE TABLE subscriptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID UNIQUE NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  plan_type subscription_plan DEFAULT 'starter',
  status subscription_status DEFAULT 'active',
  stripe_customer_id TEXT UNIQUE,
  stripe_subscription_id TEXT UNIQUE,
  current_period_start TIMESTAMP WITH TIME ZONE,
  current_period_end TIMESTAMP WITH TIME ZONE,
  cancel_at_period_end BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index for faster queries
CREATE INDEX idx_subscriptions_user_id ON subscriptions(user_id);
CREATE INDEX idx_subscriptions_stripe_customer ON subscriptions(stripe_customer_id);

-- ========================================
-- ORDERS TABLE
-- ========================================
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  ebook_id UUID NOT NULL REFERENCES ebooks(id) ON DELETE CASCADE,
  buyer_email TEXT NOT NULL,
  buyer_name TEXT,
  amount_cents INTEGER NOT NULL,
  commission_cents INTEGER NOT NULL,
  status order_status DEFAULT 'pending',
  stripe_payment_intent_id TEXT UNIQUE,
  stripe_charge_id TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  completed_at TIMESTAMP WITH TIME ZONE
);

-- Index for faster queries
CREATE INDEX idx_orders_ebook_id ON orders(ebook_id);
CREATE INDEX idx_orders_buyer_email ON orders(buyer_email);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_stripe_payment_intent ON orders(stripe_payment_intent_id);

-- ========================================
-- USAGE TRACKING TABLE
-- ========================================
CREATE TABLE usage_tracking (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  month TEXT NOT NULL, -- Format: 'YYYY-MM'
  ebooks_created INTEGER DEFAULT 0,
  edits_made INTEGER DEFAULT 0,
  pdfs_generated INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, month)
);

-- Index for faster queries
CREATE INDEX idx_usage_tracking_user_month ON usage_tracking(user_id, month);

-- ========================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ========================================

-- Enable RLS on all tables
ALTER TABLE ebooks ENABLE ROW LEVEL SECURITY;
ALTER TABLE chapters ENABLE ROW LEVEL SECURITY;
ALTER TABLE ebook_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE usage_tracking ENABLE ROW LEVEL SECURITY;

-- EBOOKS POLICIES
-- Users can view their own ebooks
CREATE POLICY "Users can view own ebooks"
  ON ebooks FOR SELECT
  USING (auth.uid() = user_id);

-- Users can view published ebooks from anyone
CREATE POLICY "Anyone can view published ebooks"
  ON ebooks FOR SELECT
  USING (status = 'published');

-- Users can create their own ebooks
CREATE POLICY "Users can create own ebooks"
  ON ebooks FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own ebooks
CREATE POLICY "Users can update own ebooks"
  ON ebooks FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own ebooks
CREATE POLICY "Users can delete own ebooks"
  ON ebooks FOR DELETE
  USING (auth.uid() = user_id);

-- CHAPTERS POLICIES
-- Users can view chapters of their own ebooks or published ebooks
CREATE POLICY "Users can view own chapters"
  ON chapters FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM ebooks
      WHERE ebooks.id = chapters.ebook_id
      AND (ebooks.user_id = auth.uid() OR ebooks.status = 'published')
    )
  );

-- Users can create chapters in their own ebooks
CREATE POLICY "Users can create chapters in own ebooks"
  ON chapters FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM ebooks
      WHERE ebooks.id = chapters.ebook_id
      AND ebooks.user_id = auth.uid()
    )
  );

-- Users can update chapters in their own ebooks
CREATE POLICY "Users can update own chapters"
  ON chapters FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM ebooks
      WHERE ebooks.id = chapters.ebook_id
      AND ebooks.user_id = auth.uid()
    )
  );

-- Users can delete chapters in their own ebooks
CREATE POLICY "Users can delete own chapters"
  ON chapters FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM ebooks
      WHERE ebooks.id = chapters.ebook_id
      AND ebooks.user_id = auth.uid()
    )
  );

-- EBOOK ASSETS POLICIES
-- Same as chapters
CREATE POLICY "Users can view assets of own or published ebooks"
  ON ebook_assets FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM ebooks
      WHERE ebooks.id = ebook_assets.ebook_id
      AND (ebooks.user_id = auth.uid() OR ebooks.status = 'published')
    )
  );

CREATE POLICY "Users can create assets in own ebooks"
  ON ebook_assets FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM ebooks
      WHERE ebooks.id = ebook_assets.ebook_id
      AND ebooks.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can delete assets in own ebooks"
  ON ebook_assets FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM ebooks
      WHERE ebooks.id = ebook_assets.ebook_id
      AND ebooks.user_id = auth.uid()
    )
  );

-- SUBSCRIPTIONS POLICIES
-- Users can only view their own subscription
CREATE POLICY "Users can view own subscription"
  ON subscriptions FOR SELECT
  USING (auth.uid() = user_id);

-- Users can update their own subscription
CREATE POLICY "Users can update own subscription"
  ON subscriptions FOR UPDATE
  USING (auth.uid() = user_id);

-- ORDERS POLICIES
-- Ebook owners can view orders for their ebooks
CREATE POLICY "Owners can view orders for their ebooks"
  ON orders FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM ebooks
      WHERE ebooks.id = orders.ebook_id
      AND ebooks.user_id = auth.uid()
    )
  );

-- USAGE TRACKING POLICIES
-- Users can only view their own usage
CREATE POLICY "Users can view own usage"
  ON usage_tracking FOR SELECT
  USING (auth.uid() = user_id);

-- ========================================
-- FUNCTIONS & TRIGGERS
-- ========================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply update_updated_at trigger to relevant tables
CREATE TRIGGER update_ebooks_updated_at
  BEFORE UPDATE ON ebooks
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_chapters_updated_at
  BEFORE UPDATE ON chapters
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_subscriptions_updated_at
  BEFORE UPDATE ON subscriptions
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_usage_tracking_updated_at
  BEFORE UPDATE ON usage_tracking
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Function to auto-create starter subscription for new users
CREATE OR REPLACE FUNCTION create_starter_subscription()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO subscriptions (user_id, plan_type, status)
  VALUES (NEW.id, 'starter', 'active');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create starter subscription on user signup
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION create_starter_subscription();

-- Function to update ebook stats when chapters change
CREATE OR REPLACE FUNCTION update_ebook_stats()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE ebooks
  SET
    total_chapters = (SELECT COUNT(*) FROM chapters WHERE ebook_id = COALESCE(NEW.ebook_id, OLD.ebook_id)),
    total_words = (SELECT COALESCE(SUM(word_count), 0) FROM chapters WHERE ebook_id = COALESCE(NEW.ebook_id, OLD.ebook_id))
  WHERE id = COALESCE(NEW.ebook_id, OLD.ebook_id);
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- Trigger to update ebook stats
CREATE TRIGGER update_ebook_stats_on_chapter_change
  AFTER INSERT OR UPDATE OR DELETE ON chapters
  FOR EACH ROW
  EXECUTE FUNCTION update_ebook_stats();
