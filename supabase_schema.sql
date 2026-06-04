-- ══════════════════════════════════════════
-- TERRASYNC — Schéma Supabase PostgreSQL
-- Exécuter dans l'éditeur SQL de Supabase
-- ══════════════════════════════════════════

-- Table des projets agroforestiers
CREATE TABLE IF NOT EXISTS projects (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL DEFAULT 'Nouveau projet',
  lang TEXT DEFAULT 'fr' CHECK (lang IN ('fr', 'en')),
  
  -- Parcelle
  pin_lat DOUBLE PRECISION,
  pin_lng DOUBLE PRECISION,
  location_name TEXT DEFAULT '',
  coords TEXT DEFAULT '',
  farm_size DECIMAL(10,2) DEFAULT 0,
  
  -- Données environnementales (JSON car structure variable)
  env_data JSONB DEFAULT '{}',
  
  -- Sélections utilisateur
  crops TEXT[] DEFAULT '{}',
  objectives TEXT[] DEFAULT '{}',
  constraints TEXT[] DEFAULT '{}',
  scenario TEXT,
  
  -- Métadonnées
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index pour recherche par utilisateur
CREATE INDEX IF NOT EXISTS idx_projects_user ON projects(user_id);
CREATE INDEX IF NOT EXISTS idx_projects_updated ON projects(updated_at DESC);

-- Table des documents uploadés
CREATE TABLE IF NOT EXISTS documents (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  file_path TEXT NOT NULL,
  file_size INTEGER DEFAULT 0,
  mime_type TEXT DEFAULT 'application/pdf',
  uploaded_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_documents_project ON documents(project_id);

-- ── Row Level Security ──
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;

-- Politiques : chaque utilisateur ne voit que ses propres données
CREATE POLICY "Users manage own projects" ON projects
  FOR ALL USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users manage own documents" ON documents
  FOR ALL USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- ── Fonction de mise à jour automatique ──
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER projects_updated_at
  BEFORE UPDATE ON projects
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at();

-- ══════════════════════════════════════════
-- CONFIGURATION STORAGE (pour les documents)
-- ══════════════════════════════════════════
-- Aller dans Supabase Dashboard → Storage → New bucket
-- Nom : "documents"
-- Public : Non
-- File size limit : 10MB
-- Allowed mime types : application/pdf, image/jpeg, image/png
