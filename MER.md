# Especificação Conceitual do Banco de Dados (MER)

## 1. Entidades

* **GENERO_MUSICAL:** Representa a classificação estilística das bandas cadastradas no sistema (ex.: Rock Alternativo, MPB, Heavy Metal).
* **BANDA:** Representa o grupo musical cadastrado no sistema, vinculado a um gênero musical.
* **INTEGRANTE:** Representa cada músico que faz parte de uma banda e executa um instrumento específico.
* **LOCAL_EVENTO:** Representa a casa de show, teatro, arena ou estabelecimento onde acontecem as apresentações.
* **EQUIPAMENTO_SOM:** Representa o inventário de equipamentos de áudio, iluminação e palco pertencentes a um local de evento.
* **SHOW_EVENTO:** Representa o evento/apresentação agendado entre uma banda e um local em uma data específica.
* **PATROCINADOR:** Representa a empresa ou marca parceira que financia ou apoia os shows da temporada.
* **SHOW_PATROCINIO:** Entidade associativa que registra os contratos e cotas de patrocínio firmados entre shows e patrocinadores.

---

## 2. Relacionamentos e Cardinalidades

* **[GENERO_MUSICAL] (1,1) — classifica — (0,N) [BANDA]**
  * **Explicação:** Um Gênero Musical pode classificar 0 ou N (várias) Bandas. Cada Banda pertence a exatamente 1 Gênero Musical.

* **[BANDA] (1,1) — possui — (1,N) [INTEGRANTE]**
  * **Explicação:** Uma Banda possui 1 ou N (vários) Integrantes. Cada Integrante pertence a exatamente 1 Banda.

* **[LOCAL_EVENTO] (1,1) — dispõe de — (0,N) [EQUIPAMENTO_SOM]**
  * **Explicação:** Um Local pode dispor de 0 ou N (vários) Equipamentos de Som. Cada Equipamento pertence a exatamente 1 Local.

* **[BANDA] (0,N) — realiza — (1,1) [SHOW_EVENTO]**
  * **Explicação:** Uma Banda pode realizar 0 ou N (vários) Shows ao longo do tempo. Cada Show é realizado por exatamente 1 Banda.

* **[LOCAL_EVENTO] (0,N) — sedia — (1,1) [SHOW_EVENTO]**
  * **Explicação:** Um Local pode sediar 0 ou N (vários) Shows. Cada Show ocorre em exatamente 1 Local específico.

* **[SHOW_EVENTO] (0,N) — recebe — (0,N) [PATROCINADOR] (via SHOW_PATROCINIO)**
  * **Explicação:** Um Show pode receber 0 ou N (vários) Patrocinadores, e um Patrocinador pode apoiar 0 ou N (vários) Shows, por meio da entidade associativa `ShowPatrocinio`.

---

## 3. Atributos

* **GeneroMusical**
  * `id_genero` (PK)
  * `nome_genero` (Único)
  * `descricao`
  * `origem_historica`
  * `ativo`

* **Banda**
  * `id_banda` (PK)
  * `nome_banda` (Único)
  * `ano_formacao`
  * `cidade_origem`
  * `cache_base`
  * `id_genero` (FK → GeneroMusical)

* **Integrante**
  * `id_integrante` (PK)
  * `nome_integrante`
  * `cpf` (Único)
  * `instrumento`
  * `telefone`
  * `data_entrada`
  * `id_banda` (FK → Banda)

* **LocalEvento**
  * `id_local` (PK)
  * `nome_local`
  * `capacidade`
  * `cidade`
  * `estado`
  * `tipo_espaco`
  * `ativo` *(adicionado na Etapa 1)*

* **EquipamentoSom**
  * `id_equipamento` (PK)
  * `nome_equipamento`
  * `categoria`
  * `quantidade`
  * `estado_conservacao`
  * `id_local` (FK → LocalEvento)

* **ShowEvento**
  * `id_show` (PK)
  * `titulo_evento`
  * `data_show`
  * `horario_abertura`
  * `preco_ingresso`
  * `status_show`
  * `observacao` *(adicionado na Etapa 1)*
  * `data_ultima_atualizacao` *(adicionado na Etapa 1)*
  * `id_banda` (FK → Banda)
  * `id_local` (FK → LocalEvento)

* **Patrocinador**
  * `id_patrocinador` (PK)
  * `nome_empresa`
  * `cnpj` (Único)
  * `segmento`
  * `email_contato` (Único)

* **ShowPatrocinio**
  * `id_show` (PK, FK → ShowEvento)
  * `id_patrocinador` (PK, FK → Patrocinador)
  * `valor_cota`
  * `tipo_cota`
  * `data_contrato`

---

## 4. Diagrama Entidade e Relacionamento (DER)

```mermaid
erDiagram
    GENERO_MUSICAL ||--o{ BANDA : classifica
    BANDA ||--|{ INTEGRANTE : possui
    LOCAL_EVENTO ||--o{ EQUIPAMENTO_SOM : dispoe
    BANDA ||--o{ SHOW_EVENTO : realiza
    LOCAL_EVENTO ||--o{ SHOW_EVENTO : sedia
    SHOW_EVENTO ||--o{ SHOW_PATROCINIO : recebe
    PATROCINADOR ||--o{ SHOW_PATROCINIO : financia

    GENERO_MUSICAL {
        int id_genero PK
        string nome_genero
        string descricao
        string origem_historica
        boolean ativo
    }

    BANDA {
        int id_banda PK
        string nome_banda
        int ano_formacao
        string cidade_origem
        decimal cache_base
        int id_genero FK
    }

    INTEGRANTE {
        int id_integrante PK
        string nome_integrante
        string cpf
        string instrumento
        string telefone
        date data_entrada
        int id_banda FK
    }

    LOCAL_EVENTO {
        int id_local PK
        string nome_local
        int capacidade
        string cidade
        string estado
        string tipo_espaco
        boolean ativo
    }

    EQUIPAMENTO_SOM {
        int id_equipamento PK
        string nome_equipamento
        string categoria
        int quantidade
        string estado_conservacao
        int id_local FK
    }

    SHOW_EVENTO {
        int id_show PK
        string titulo_evento
        date data_show
        time horario_abertura
        decimal preco_ingresso
        string status_show
        string observacao
        timestamp data_ultima_atualizacao
        int id_banda FK
        int id_local FK
    }

    PATROCINADOR {
        int id_patrocinador PK
        string nome_empresa
        string cnpj
        string segmento
        string email_contato
    }

    SHOW_PATROCINIO {
        int id_show PK_FK
        int id_patrocinador PK_FK
        decimal valor_cota
        string tipo_cota
        date data_contrato
    }
