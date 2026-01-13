# 📱 uFood: Especificação Funcional (MVP v2.0)

> **Slogan Interno:** *Alimente o sujeito, não o sintoma.* > **Conceito:** Diário alimentar e emocional baseado em psicanálise (Freud/Lacan) e Comer Intuitivo.  
> **Stack:** Flutter + SQLite (Local).

---

## 1. Visão Geral e Arquitetura
O app se diferencia por não separar "Comida" de "Sentimento". Ambos coexistem na mesma **Timeline Diária** para visualizar a relação de *causa e efeito* (Sentimento → Ato de Comer → Sentimento Pós).

O foco é a **qualificação** da experiência alimentar, removendo métricas de culpa (calorias, peso) e inserindo métricas de consciência (emoção, contexto).

---

## 2. Módulos e Funcionalidades

### 🎙️ Módulo 1: O Inventário do Dia (Inputs)
Acesso rápido via botão principal (FAB). Divide-se em dois fluxos:

#### 1.1 Feature: Registro Alimentar ("O Objeto")
Permite catalogar o que foi comido com foco no contexto.

* **Input Visual/Textual:**
    * **Descrição:** Texto livre (ex: "Duas fatias de pizza fria").
    * **Foto (Opcional):** Captura da câmera. *Objetivo: Concretizar o ato (Real).*
* **Seletores de Contexto (Tags):**
    * *Onde?* (Casa, Trabalho, Rua, Cama, Frente à TV).
    * *Com quem?* (Sozinho, Família, Colegas, Date).
* **Escala Sensorial (Pós-ato):**
    * *Sabor:* (Gostoso / Neutro / Ruim / Não senti o gosto).
    * *Saciedade:* (Leve / Satisfeito / Estufado).

#### 1.2 Feature: Registro Emocional ("O Sujeito")
Focado na "Cura pela Fala" (*Talking Cure*).

* **Input de Voz (Voice-to-Text):**
    * Botão de microfone para gravar breves desabafos ("Audio Notes").
    * Transcrição automática para texto (usado na análise de dados).
* **A Triagem da Fome (Categorização):**
    * O usuário classifica a origem da fome:
        1.  **Fome do Corpo** (Necessidade biológica).
        2.  **Fome da Boca/Coração** (Demanda de afeto/conforto).
        3.  **Compulsão** (Urgência do Id).

---

### 📅 Módulo 2: A Narrativa (Timeline)
Tela principal ("Home"). Visualização cronológica mista.

* **Feed Diário:**
    * Eventos ordenados por hora (descendente).
    * Permite ver o encadeamento lógico.
    * *Exemplo:*
        * `[14:00]` 😶 **Sentimento:** "Estressado com o deploy."
        * `[14:10]` 🍔 **Alimento:** Fast Food + Refrigerante (Tag: *Mesa do escritório*).
        * `[14:30]` 📉 **Sentimento:** "Pesado e culpado."

---

### 🚨 Módulo 3: Intervenção ("O Corte")
Ferramentas para interrupção de crises de compulsão.

#### 3.1 Feature: Botão SOS (Panic Button)
* **Ação:** Inicia um **Timer de Elaboração** (ex: 3 a 5 min).
* **Interface:** Tela limpa (cor sólida, roxo/azul escuro) exibindo **Significantes Mestres** (frases reflexivas):
    * *"O que você quer calar com essa comida?"*
    * *"Isso é fome ou ansiedade?"*
    * *"A quem essa fome se dirige?"*
* **Objetivo:** Criar um tempo lógico entre o Impulso e o Ato.

---

### 🪞 Módulo 4: O Espelho (Analytics)
Visualização de padrões sem números de dieta.

#### 4.1 Feature: Nuvem de Significantes
* Exibe as palavras mais frequentes nos registros de texto e transcrições.
* *Insight:* O usuário visualiza conexões (ex: "TRABALHO" aparece grande ao lado de "DOCE").

#### 4.2 Feature: Calendário de Humor
* Vista mensal colorida pela **emoção predominante** do dia.
* Identificação de ciclos temporais (ex: ansiedade aos domingos à noite).

---

## 3. Regras de Negócio (Anti-Superego)

1.  **Zero Number Policy:** Proibido inputs de calorias (kcal), gramas ou macros.
2.  **Zero Peso:** Proibido registro de peso corporal (kg).
3.  **Edição Livre:** O usuário pode editar registros passados (incentivo à honestidade, não à precisão fiscal).
4.  **Privacidade Total:** Dados armazenados localmente ou criptografados. O app é um confessor mudo.

---

## 4. Modelo de Dados Sugerido (Draft SQL)

Estrutura unificada de eventos para facilitar a timeline.

```sql
-- Tabela principal de eventos (Timeline)
CREATE TABLE Events (
    id TEXT PRIMARY KEY,
    datetime INTEGER NOT NULL, -- Unix Timestamp
    type TEXT NOT NULL,        -- 'FOOD' ou 'FEELING'
    content_text TEXT,         -- Descrição comida ou transcrição áudio
    audio_path TEXT,           -- Caminho local do arquivo de voz
    image_path TEXT,           -- Caminho local da foto
    
    -- Campos específicos de Comida
    satiety_level INTEGER,     -- 1 a 5
    taste_level INTEGER,       -- 1 a 5
    
    -- Campos específicos de Sentimento
    emotion_category TEXT,     -- 'Necessidade', 'Demanda', 'Compulsão'
    dominant_feeling TEXT      -- ex: 'Raiva', 'Tédio' (pode vir de IA ou tag)
);

-- Tabela de Tags (Contexto e Emoções personalizadas)
CREATE TABLE Tags (
    id TEXT PRIMARY KEY,
    event_id TEXT,             -- FK para Events
    tag_name TEXT,             -- ex: "Casa da Sogra", "Ansiedade"
    tag_type TEXT              -- 'CONTEXT' ou 'EMOTION'
);
```

## 5. UI/UX Guidelines

1. Tema: Dark Mode (default). Cores frias e introspectivas (Roxo profundo, Azul Petróleo, Cinza Chumbo).

2. Tipografia: Limpa, sans-serif, com boa leiturabilidade.

3. Feedback: Vibração suave (Haptic Feedback) ao concluir um registro