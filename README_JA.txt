提出準備版（2026-12-19）
REPORT.md: 英語研究報告。POST.txt: 投稿文案。original/: R107原本（変更なし）。
公開前に著者名・AIとの分担を本人確認し、独立査読の原本・ログ・独立コードを追加してください。現在は査読結果のユーザー提供要約のみです。世界記録は断定しません。コードは査読済みと報告された原本を保持し、変更版を混ぜていません。
再実行: original/Erdos647_R107.zip を展開し、python3 Erdos647_R107_gate.py、g++ -O3 -std=c++17 -fopenmp Erdos647_R107.cpp -lgmpxx -lgmp -o scan、OMP_NUM_THREADS=9 ./scan 1250 1260。Linux x86_64 LP64、GMP、OpenMPを使用。入力はこの固定値に限定。対照実験 ./scan 1220 1221 は終了コード4が期待値。
提出先: https://www.erdosproblems.com/647 および https://cairn-commons.com/claims/C-150 。公開投稿は未実施。
