# Configuracao declarativa do NixOS: define o sistema instalado nesta VM.
# Aplique alteracoes com `sudo nixos-rebuild switch`.

{ config, pkgs, ... }:

{
  imports =
    [ # Importa configuracoes detectadas para o hardware desta maquina virtual.
      ./hardware-configuration.nix
    ];

  # Habilita o GRUB como carregador do sistema.
  boot.loader.grub.enable = true;
  # Disco virtual onde o GRUB sera instalado; confirme que a VM usa /dev/sda.
  boot.loader.grub.device = "/dev/sda";
  # Permite ao GRUB procurar outros sistemas operacionais instalados.
  boot.loader.grub.useOSProber = true;

  # Nome que identifica esta maquina na rede.
  networking.hostName = "nixos";
  # Habilitaria Wi-Fi via wpa_supplicant; normalmente nao e necessario em uma VM.
  # networking.wireless.enable = true;

  # Proxy de rede, caso a conexao exija um. Estas opcoes estao desativadas.
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Gerencia conexoes de rede por meio do NetworkManager.
  networking.networkmanager.enable = true;

  # Fuso horario usado pelo sistema.
  time.timeZone = "America/Araguaina";

  # Localidade principal, usada como padrao para programas e mensagens.
  i18n.defaultLocale = "en_US.UTF-8";

  # Localidades usadas para formatos regionais em portugues do Brasil.
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Habilita o servidor grafico X11.
  services.xserver.enable = true;

  # Habilita SDDM como tela de login grafica.
  services.displayManager.sddm.enable = true;
  # Instala e habilita o ambiente grafico KDE Plasma 6.
  services.desktopManager.plasma6.enable = true;

  # Configura o teclado do X11 para o layout US, sem variante adicional.
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Habilita o servico CUPS para impressao.
  services.printing.enable = true;

  # Desativa o PulseAudio separado; PipeWire fornece os servicos de audio.
  services.pulseaudio.enable = false;
  # Habilita rtkit para gerenciar prioridade de audio em tempo real.
  security.rtkit.enable = true;
  # Habilita PipeWire e suas interfaces de audio ALSA e PulseAudio.
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # Descomente para habilitar suporte a aplicacoes que usam JACK.
    # jack.enable = true;
  };

  # Suporte a touchpad, normalmente habilitado pelo ambiente grafico.
  # services.libinput.enable = true;

  # Cria a conta normal "paulo"; defina a senha com `passwd paulo`.
  users.users."paulo" = {
    isNormalUser = true;
    description = "Paulo";
    # networkmanager gerencia a rede; wheel permite usar sudo; docker controla
    # containers e concede privilegios equivalentes aos de root.
    extraGroups = [ "networkmanager" "wheel" "docker"];
    # Pacotes instalados especificamente para este usuario.
    packages = with pkgs; [
      kdePackages.kate
      # thunderbird
    ];
  };

  # Habilita e instala o navegador Firefox.
  programs.firefox.enable = true;

  # Pacotes disponiveis globalmente para todos os usuarios.
  # Consulte search.nixos.org para pesquisar pacotes e opcoes do NixOS.
  
  # Habilita e inicia o daemon Docker para executar containers.
  virtualisation.docker.enable = true;

  # Ferramentas instaladas globalmente no sistema.
  environment.systemPackages = with pkgs; [
    git           # Baixa e gerencia codigo-fonte.
    curl          # Faz requisicoes HTTP e transfere dados via terminal.
    wget          # Baixa arquivos da internet pelo terminal.
    docker-compose # Ferramenta Compose usada para orquestrar containers.
  ];

  # Opcoes adicionais de programas; permanecem desativadas.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # Habilitaria o servico SSH para conexoes remotas a esta VM.
  # services.openssh.enable = true;

  # Exemplos de portas que poderiam ser liberadas no firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Desativar o firewall inteiro nao e recomendado.
  # networking.firewall.enable = false;

  # Poderia preservar uma copia da configuracao ativa em /run/current-system.
  # system.copySystemConfiguration = true;

  # Mantem valores padrao compativeis com a versao em que o NixOS foi instalado.
  # Nao atualiza o sistema nem escolhe a versao dos pacotes; evite altera-lo.
  system.stateVersion = "26.05";
  # Habilita os comandos modernos do Nix e o suporte experimental a flakes.
  nix.settings.experimental-features = ["nix-command" "flakes"];
}
