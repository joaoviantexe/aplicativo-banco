🔗 [This document is also available in English](README.en.md)

# 📝 Descrição do Projeto

Aplicação mobile de um banco digital com sistemas de autenticação, transferência de saldo, cotação de moedas em tempo real e histórico de transações, desenvolvido com Flutter e Firebase.

# ▶️ Instruções de Acesso

APKs prontos em [releases](https://github.com/joaoviantexe/aplicativo-banco/releases)

---

Ao se ter o [git](https://git-scm.com/install/) e o [Flutter SDK](https://docs.flutter.dev/get-started/install) instalados na máquina, o projeto pode ser executado ao clonar o repositório utilizando o seguinte comando no terminal:  
`git clone https://github.com/joaoviantexe/aplicativo-banco.git`

Antes de inicializar, renomeie o arquivo `.env.example` para `.env` e preencha a sua chave de API da HGBrasil.
Ao estar localizada na pasta raiz do projeto, você precisará configurar o Firebase executando o comando abaixo:  
`flutterfire configure`

Depois utilizar o seguinte comando para instalar as dependências do projeto:  
`flutter pub get`

E então para inicializar em um dispositivo conectado ou emulador:  
`flutter run`

Para gerar o APK de release otimizado manualmente:  
`flutter build apk --split-per-abi --release`

# 📋 Dados da Atividade

- Data: 31/05/2026
- Disciplina: Programação Mobile Coding
- Curso: Ciência da Computação
- Alunos: [João Carlos Viana Teixeira](https://github.com/joaoviantexe)
- Docente: Maurício Aldenor Souza dos Santos
- Instituição de Ensino: Universidade da Amazônia (UNAMA)
