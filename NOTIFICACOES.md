# 🔔 Configuração do Sistema de Notificações Dinâmicas

## 📋 Visão Geral

O sistema de notificações agora é **totalmente dinâmico** e busca dados em tempo real do Supabase. As notificações são geradas automaticamente quando:

- ✅ Uma nova motorizada é registrada
- 🚨 Uma moto é reportada como roubada
- ⚠️ Uma moto é apreendida
- 💰 Um pagamento é confirmado
- 📝 Qualquer evento importante no sistema

## 🚀 Como Configurar

### Passo 1: Executar o Script SQL no Supabase

1. Acesse o **Supabase Dashboard**: https://app.supabase.com
2. Selecione seu projeto **MotoGest**
3. Vá para **SQL Editor** no menu lateral
4. Copie todo o conteúdo do arquivo `database/notifications_setup.sql`
5. Cole no editor SQL e clique em **Run**

Este script irá:
- ✅ Criar a tabela `notifications`
- ✅ Configurar índices para melhor performance
- ✅ Habilitar Row Level Security (RLS)
- ✅ Criar triggers automáticos para gerar notificações
- ✅ Inserir notificações de exemplo

### Passo 2: Verificar a Tabela

Após executar o script, verifique se a tabela foi criada:

```sql
SELECT * FROM notifications ORDER BY created_at DESC;
```

Você deve ver 3 notificações de exemplo.

## 📊 Estrutura da Tabela

```sql
notifications
├── id (UUID) - Identificador único
├── user_id (UUID) - ID do usuário (NULL = notificação global)
├── title (TEXT) - Título da notificação
├── message (TEXT) - Mensagem detalhada
├── type (TEXT) - Tipo: 'info', 'success', 'warning', 'danger'
├── read (BOOLEAN) - Se foi lida ou não
└── created_at (TIMESTAMP) - Data/hora de criação
```

## 🔄 Notificações Automáticas

### Triggers Configurados:

1. **Moto Roubada** 🚨
   - Quando: `status` muda para "Roubada"
   - Tipo: `danger`
   - Exemplo: "Uma Honda Ace (MC98urue) foi reportada como roubada."

2. **Moto Apreendida** ⚠️
   - Quando: `status` muda para "Apreendida"
   - Tipo: `warning`
   - Exemplo: "Uma Suzuki Rato (XYZ-987-MP) foi apreendida no posto Sanjala."

3. **Novo Registro** 📝
   - Quando: Nova motorizada é inserida
   - Tipo: `info`
   - Exemplo: "Gabriel Avelino Palichi registrou uma nova motorizada (MC98urue)."

## 🎯 Funcionalidades Implementadas

### No Frontend (Layout.tsx):

- ✅ **Busca Automática**: Carrega notificações ao abrir a aplicação
- ✅ **Tempo Real**: Atualiza automaticamente quando novas notificações são criadas
- ✅ **Marcar como Lida**: Clique em uma notificação para marcá-la
- ✅ **Marcar Todas**: Botão para marcar todas como lidas
- ✅ **Formatação de Tempo**: "5 min atrás", "2h atrás", "Ontem", etc.
- ✅ **Fallback**: Usa dados mock se o banco falhar
- ✅ **Limite**: Mostra as 10 notificações mais recentes

### Segurança (RLS):

- ✅ Usuários só veem suas próprias notificações
- ✅ Notificações globais (user_id = NULL) são visíveis para todos
- ✅ Usuários só podem marcar suas próprias notificações como lidas

## 🧪 Como Testar

### 1. Testar Notificação de Roubo:

```sql
-- Simular roubo de uma moto
UPDATE motorbikes 
SET status = 'Roubada', 
    administrative_post = 'Massenger',
    incident_date = CURRENT_DATE,
    incident_time = CURRENT_TIME
WHERE plate = 'MC98urue';
```

Você verá uma nova notificação vermelha aparecer automaticamente!

### 2. Testar Notificação de Apreensão:

```sql
-- Simular apreensão
UPDATE motorbikes 
SET status = 'Apreendida',
    administrative_post = 'Lulumile'
WHERE plate = 'XYZ-987-MP';
```

### 3. Testar Novo Registro:

Simplesmente registre uma nova motorizada pela interface do sistema.

## 📱 Criar Notificações Manualmente

Você pode criar notificações personalizadas via SQL:

```sql
-- Notificação global (todos veem)
INSERT INTO notifications (title, message, type)
VALUES ('Manutenção Programada', 'O sistema estará em manutenção amanhã às 2h.', 'warning');

-- Notificação para usuário específico
INSERT INTO notifications (title, message, type, user_id)
VALUES ('Pagamento Aprovado', 'Seu pagamento de IAV foi confirmado.', 'success', 'USER_UUID_AQUI');
```

## 🎨 Tipos de Notificação

| Tipo | Cor | Uso |
|------|-----|-----|
| `info` | 🔵 Azul | Informações gerais |
| `success` | 🟢 Verde | Ações bem-sucedidas |
| `warning` | 🟠 Laranja | Avisos importantes |
| `danger` | 🔴 Vermelho | Alertas críticos |

## 🔧 Solução de Problemas

### Notificações não aparecem?

1. Verifique se executou o script SQL
2. Verifique se há notificações no banco:
   ```sql
   SELECT * FROM notifications;
   ```
3. Verifique o console do navegador (F12) para erros

### Notificações não atualizam em tempo real?

1. Verifique se o Realtime está habilitado no Supabase
2. Vá em **Database** → **Replication** → Habilite `notifications`

### Erro de permissão?

Verifique se as políticas RLS estão ativas:
```sql
SELECT * FROM pg_policies WHERE tablename = 'notifications';
```

## 📈 Próximos Passos

Para expandir o sistema de notificações:

1. **Adicionar mais triggers** para outros eventos
2. **Notificações push** via navegador
3. **Filtros** por tipo de notificação
4. **Histórico completo** de notificações
5. **Configurações** para desativar certos tipos

---

**Sistema implementado com sucesso!** 🎉
