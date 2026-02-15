-- Configuração do Storage para MotoGest
-- Executar este SQL no Editor de SQL do Supabase

-- 1. Criar o bucket de avatars (Público)
INSERT INTO storage.buckets (id, name, public) 
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- 2. Criar o bucket de sistema (Público - para logos)
INSERT INTO storage.buckets (id, name, public) 
VALUES ('system', 'system', true)
ON CONFLICT (id) DO NOTHING;

-- 3. Criar o bucket de documentos (Público - para fotos de motos, BI, etc.)
INSERT INTO storage.buckets (id, name, public) 
VALUES ('documents', 'documents', true)
ON CONFLICT (id) DO NOTHING;

-- políticas para bucket 'avatars'
DROP POLICY IF EXISTS "Avatars públicos" ON storage.objects;
CREATE POLICY "Avatars públicos" ON storage.objects
  FOR SELECT USING (bucket_id = 'avatars');

DROP POLICY IF EXISTS "Usuários autenticados podem subir avatars" ON storage.objects;
CREATE POLICY "Usuários autenticados podem subir avatars" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Usuários podem atualizar logos e avatars" ON storage.objects;
CREATE POLICY "Usuários podem atualizar logos e avatars" ON storage.objects
  FOR ALL USING (auth.role() = 'authenticated');

-- políticas para bucket 'system'
DROP POLICY IF EXISTS "Arquivos de sistema públicos" ON storage.objects;
CREATE POLICY "Arquivos de sistema públicos" ON storage.objects
  FOR SELECT USING (bucket_id = 'system');

DROP POLICY IF EXISTS "Apenas Admins gerenciam arquivos de sistema" ON storage.objects;
CREATE POLICY "Apenas Admins gerenciam arquivos de sistema" ON storage.objects
  FOR ALL USING (
    bucket_id = 'system' AND 
    EXISTS (
      SELECT 1 FROM public.profiles 
      WHERE id = auth.uid() AND role = 'Administrador'
    )
  );

-- políticas para bucket 'documents'
DROP POLICY IF EXISTS "Documentos públicos" ON storage.objects;
CREATE POLICY "Documentos públicos" ON storage.objects
  FOR SELECT USING (bucket_id = 'documents');

DROP POLICY IF EXISTS "Usuários autenticados podem gerenciar documentos" ON storage.objects;
CREATE POLICY "Usuários autenticados podem gerenciar documentos" ON storage.objects
  FOR ALL USING (bucket_id = 'documents' AND auth.role() = 'authenticated');
