# A viagem de Juninho

Jogo 3D em terceira pessoa feito em **Godot 4.6** (testado também no 4.7), para a disciplina de Computação Gráfica e Realidade Virtual (UNIFOR).
No primeiro dia de aula, Juninho atravessa os blocos **K (Direito), T (Moda), C (Arquitetura) e J (Computação)** até chegar à sala.

Equipe: Mateus Farias, Pedro Roberto e Davi de Cerqueira.

## Como abrir
1. Instale o Godot 4.6.1 ou mais novo.
2. No gerenciador de projetos, **Importar** e escolha o `project.godot` desta pasta.
3. Aperte **F5**. A cena principal é `Menu.tscn`.

## Controles
- WASD / setas: mover
- Mouse: câmera (clique para capturar, Esc solta)
- Espaço: pular / avançar diálogo
- E: conversar com o professor
- R: recarregar a fase atual

## Como jogar
- Em cada bloco, fale com o professor (E) e colete **ao menos 3 itens** para liberar a saída (K: diplomas, T: roupas, C: plantas, J: códigos).
- Pegue **5 itens por bloco (20 no total)** para conquistar a **platina** no final.
- Quedas e capturas contam na mesma contagem. **Na terceira morte, a viagem recomeça no bloco K.**
- No bloco J há um salto obrigatório e uma **última corrida de 12 segundos** até a sala.

## Recurso computacional
Os seguranças (`seguranca.gd`, `seguranca_t.gd`, `seguranca_c.gd`, `seguranca_final.gd`) patrulham um **grafo** de waypoints com **lista de adjacência**. Ao ver o jogador, usam **busca em largura (BFS)**, com fila e mapa de predecessores, para escolher a rota de perseguição.

Mais detalhes em `ENTREGA-FINAL.txt`.