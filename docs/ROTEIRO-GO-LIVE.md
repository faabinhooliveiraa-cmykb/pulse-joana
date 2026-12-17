# Roteiro de início do uso real (PC da clínica)

Para a Joana, passo a passo. Só cadastre pacientes reais depois do passo 8.

1. **Baixar o Pulso** no PC da clínica (pasta `pulse-joana`, por exemplo em `C:\Pulso`).
2. **Instalar:** botão direito em `deploy\windows\configurar-pc.ps1` > *Executar com PowerShell* como Administrador. Se instalar o Node.js, feche, reabra o PowerShell como Administrador e rode de novo. Para guardar backup em outro disco/pendrive: `.\configurar-pc.ps1 -PastaExterna "D:\BackupPulso"`.
3. **Abrir** `http://localhost:4320`. Nos outros aparelhos da rede da clínica, use o endereço que o script mostrou no final.
4. **Criar a conta de administradora** em `/setup` (`http://localhost:4320/setup`). O **código de instalação** está no arquivo `logs\pulso.log` (procure "código de instalação"). Use senha longa e só sua. Ative a verificação em duas etapas (2FA) no perfil.
5. **Ligar seu login ao seu cadastro de profissional:** na tela inicial (primeiro acesso) informe nome, CREFITO-8/456174-F e CBO de fisioterapeuta (2236-05). Sem isso não é possível assinar evoluções.
6. **Ajustar Configurações:** horário (seg–sex 8h–20h, sáb 8h–12h) e telefone, CNPJ, e-mail. **Cadastrar Serviços:** nome, duração (50 min), valor e sinal. Pix, WhatsApp e site público podem ficar para depois.
7. **Guardar a chave de segurança:** copie `data\.pulso-secret.key` para um pendrive ou lugar seguro, fora do PC. Sem ela, um backup restaurado não abre os dados protegidos.
8. **Testar backup e restauração** com paciente fictício:
   1. Cadastre "Paciente Teste", agende e faça uma evolução.
   2. Rode o backup: `node scripts\backup.mjs backups` (o agendamento diário às 22h já foi criado). Confira o arquivo em `backups\`.
   3. Rode `deploy\windows\restaurar.bat backups\pulso-AAAA-MM-DD-HH-MM-SS.sqlite` e confira que o sistema volta com os dados.
   4. Exclua ou arquive o paciente de teste.
9. **Só então** cadastre pacientes reais, com o consentimento LGPD (documentos em `docs`/raiz do projeto).
10. **Rotina:** confira de vez em quando que existe backup recente em `backups\` (e na pasta externa) e não deixe o PC dormir/desligar durante o atendimento.

Dúvidas ou erros: veja `logs\pulso.log` e avise.
