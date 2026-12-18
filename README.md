# Sistema Catálogo de Bandas e Shows

## Minimundo (Descrição Detalhada do Contexto)

No cenário do mercado musical independente, o gerenciamento de eventos, o agendamento de apresentações e o controle administrativo de grupos musicais costumam ocorrer de forma descentralizada — muitas vezes por meio de planilhas isoladas ou anotações manuais —, o que torna o processo suscetível a falhas de organização, conflitos de datas e perda de informações.

O **Sistema Catálogo de Bandas e Shows** foi projetado para resolver esse problema de falta de centralização de dados, oferecendo uma base relacional estruturada que permite a organizadores de eventos, produtores e empresários gerenciar de maneira integrada as bandas cadastradas, seus respectivos integrantes, os espaços disponíveis para apresentações, os equipamentos técnicos, o histórico completo de shows e os patrocínios firmados.

Para atender às necessidades operacionais do negócio, o banco de dados controla oito entidades principais:

* **Gêneros Musicais (`GeneroMusical`):** Catálogo padronizado de estilos musicais (nome, descrição, origem histórica e status ativo) que classifica as bandas do sistema.
* **Cadastro de Bandas (`Banda`):** Cada grupo musical registrado contém seu nome oficial, gênero musical vinculado, ano de formação, cidade de origem e cachê base.
* **Gestão de Integrantes (`Integrante`):** Toda banda é composta por um ou mais músicos. Para cada músico, o sistema armazena o nome completo, CPF (identificador único), telefone de contato, instrumento principal e data de entrada. Por regra de negócio, cada músico pertence a apenas uma banda.
* **Locais de Espetáculos (`LocalEvento`):** Catálogo de espaços físicos aptos a receber eventos (casas de shows, teatros, arenas), registrando nome, capacidade máxima, cidade, estado, tipo de espaço e indicador de status ativo (`ativo`).
* **Equipamentos de Som e Luz (`EquipamentoSom`):** Inventário técnico pertencente a cada local de evento, controlando nome do equipamento, categoria, quantidade e estado de conservação.
* **Agendamento e Histórico de Shows (`ShowEvento`):** Vincula uma banda específica a um local em uma data e horário determinados, registrando título do evento, preço do ingresso, status (`Agendado`, `Realizado` ou `Cancelado`), observações operacionais e data da última atualização. Uma banda pode realizar vários shows e um local pode sediar várias apresentações, mas cada show pertence a uma única banda e ocorre em um único local.
* **Patrocinadores (`Patrocinador`):** Cadastro de empresas e marcas parceiras que financiam ou apoiam os espetáculos, com CNPJ único, segmento e e-mail de contato.
* **Cotas de Patrocínio (`ShowPatrocinio`):** Relacionamento associativo (N:M) entre shows e patrocinadores, armazenando valor da cota, tipo de cota e data do contrato.

Com essa estrutura centralizada, o sistema garante a integridade referencial das informações e permite executar consultas gerenciais essenciais para a rotina dos produtores, como agenda consolidada de shows, identificação de patrocinadores ociosos e indicadores de arrecadação por gênero musical.

## Diagrama

O diagrama Entidade-Relacionamento (DER) completo e atualizado está documentado no arquivo [`MER.md`](./MER.md).

```mermaid
erDiagram
    GENERO_MUSICAL ||--o{ BANDA : classifica
    BANDA ||--|{ INTEGRANTE : possui
    LOCAL_EVENTO ||--o{ EQUIPAMENTO_SOM : dispoe
    BANDA ||--o{ SHOW_EVENTO : realiza
    LOCAL_EVENTO ||--o{ SHOW_EVENTO : sedia
    SHOW_EVENTO ||--o{ SHOW_PATROCINIO : recebe
    PATROCINADOR ||--o{ SHOW_PATROCINIO : financia
<img width="1344" height="756" alt="image" src="https://github.com/user-attachments/assets/19f807d9-afb3-422c-8d0d-261e73b7ad91" />

































































































































































