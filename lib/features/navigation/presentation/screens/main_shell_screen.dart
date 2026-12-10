import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/eco_brand_logo.dart';
import '../../../admin/presentation/screens/super_admin_screen.dart';
import '../../../auth/data/auth_service.dart';
import '../../../consultor/data/consultor_repository.dart';
import '../../../consultor/presentation/screens/consultor_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../notificacoes/presentation/screens/notificacoes_screen.dart';
import '../../../processos/presentation/screens/processos_list_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';

class _NavDestino {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Widget screen;

  const _NavDestino({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.screen,
  });
}

class MainShellScreen extends StatefulWidget {
  final ConsultorRepository consultorRepository;
  final AuthService authService;

  const MainShellScreen({
    super.key,
    this.consultorRepository = const ConsultorRepository(),
    this.authService = const AuthService(),
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  int _refreshTick = 0;
  PerfilAcessoModel _perfil = const PerfilAcessoModel();

  @override
  void initState() {
    super.initState();
    _carregarPerfil();
  }

  Future<void> _carregarPerfil() async {
    final perfil = await widget.consultorRepository.getPerfilAcessoAtual();
    if (!mounted) return;
    setState(() {
      _perfil = perfil;
      if (perfil.isAdmin || perfil.isConsultor) {
        _currentIndex = 0;
      }
    });
  }

  Future<void> _recarregarPerfilSilencioso() async {
    final perfil = await widget.consultorRepository.getPerfilAcessoAtual();
    if (!mounted) return;
    setState(() => _perfil = perfil);
  }

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
    _recarregarPerfilSilencioso();
  }

  void _triggerRefresh() {
    setState(() => _refreshTick++);
    _recarregarPerfilSilencioso();
  }

  void _goHomeAndRefresh(int homeIndex) {
    setState(() {
      _currentIndex = homeIndex;
      _refreshTick++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_perfil.ativo) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 44,
                    color: AppColors.statusComPendencia,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Acesso desativado pela administração',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Entre em contato com o administrador da EcoGestão para reativar seu acesso.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () => widget.authService.signOut(),
                    child: const Text('Sair da conta'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final destinos = <_NavDestino>[];
    if (_perfil.isAdmin) {
      destinos.add(
        _NavDestino(
          label: 'Admin',
          icon: Icons.admin_panel_settings_outlined,
          activeIcon: Icons.admin_panel_settings_rounded,
          screen: SuperAdminScreen(
            refreshTick: _refreshTick,
            onDataChanged: _triggerRefresh,
          ),
        ),
      );
    }
    if (_perfil.isConsultorOuAdmin) {
      destinos.add(
        _NavDestino(
          label: 'Consultoria',
          icon: Icons.engineering_outlined,
          activeIcon: Icons.engineering_rounded,
          screen: ConsultorScreen(
            refreshTick: _refreshTick,
            onDataChanged: _triggerRefresh,
            permissoes: _perfil.permissoes,
          ),
        ),
      );
    }

    final homeIndex = destinos.length;
    final processosIndex = homeIndex + 1;

    destinos.addAll([
      _NavDestino(
        label: 'Início',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        screen: HomeScreen(
          refreshTick: _refreshTick,
          onNavigateToProcessos: () => _selectTab(processosIndex),
          onDataChanged: _triggerRefresh,
        ),
      ),
      _NavDestino(
        label: 'Processos',
        icon: Icons.folder_outlined,
        activeIcon: Icons.folder_rounded,
        screen: ProcessosListScreen(
          refreshTick: _refreshTick,
          onNavigateToHome: () => _goHomeAndRefresh(homeIndex),
          onDataChanged: _triggerRefresh,
          podeCadastrarProcessos:
              _perfil.temPermissao('pode_cadastrar_processos'),
          podeCadastrarOrgaos: _perfil.temPermissao('pode_cadastrar_orgaos'),
        ),
      ),
      _NavDestino(
        label: 'Notificações',
        icon: Icons.notifications_outlined,
        activeIcon: Icons.notifications_rounded,
        screen: NotificacoesScreen(
          refreshTick: _refreshTick,
          onDataChanged: _triggerRefresh,
        ),
      ),
      _NavDestino(
        label: 'Perfil',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        screen: ProfileScreen(
          onProfileUpdated: _triggerRefresh,
        ),
      ),
    ]);

    final safeIndex = _currentIndex >= destinos.length ? 0 : _currentIndex;
    final perfilIndex = destinos.length - 1;
    final badgeLabel = _perfil.isAdmin
        ? 'SuperAdmin'
        : _perfil.isConsultor
            ? 'Consultor Ambiental'
            : 'Portal do Cliente';

    final user = widget.authService.currentUser;
    final nomeUsuario = (user?.userMetadata?['nome_completo'] as String?) ??
        user?.email?.split('@').first ??
        'Usuário';
    final emailUsuario = user?.email ?? '';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        if (isDesktop) {
          final perfilSelecionado = safeIndex == perfilIndex;
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Row(
              children: [
                Container(
                  width: 260,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(right: BorderSide(color: AppColors.border)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 22, 20, 12),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: EcoBrandLogo(
                            showSubtitle: true,
                            iconSize: 26,
                            titleSize: 19,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            badgeLabel,
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: perfilIndex,
                          itemBuilder: (context, index) {
                            final item = destinos[index];
                            final selected = index == safeIndex;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Material(
                                color: selected
                                    ? AppColors.primaryLight
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                child: ListTile(
                                  dense: true,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  leading: Icon(
                                    selected ? item.activeIcon : item.icon,
                                    color: selected
                                        ? AppColors.primaryDark
                                        : AppColors.textSecondary,
                                  ),
                                  title: Text(
                                    item.label,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: selected
                                          ? AppColors.primaryDark
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  onTap: () => _selectTab(index),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Material(
                          color: perfilSelecionado
                              ? AppColors.primaryLight
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _selectTab(perfilIndex),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: perfilSelecionado
                                        ? Colors.white
                                        : AppColors.primaryLight,
                                    child: Text(
                                      nomeUsuario.isNotEmpty
                                          ? nomeUsuario[0].toUpperCase()
                                          : 'U',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          nomeUsuario,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: perfilSelecionado
                                                ? AppColors.primaryDark
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                        if (emailUsuario.isNotEmpty)
                                          Text(
                                            emailUsuario,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    perfilSelecionado
                                        ? Icons.person_rounded
                                        : Icons.person_outline_rounded,
                                    size: 18,
                                    color: perfilSelecionado
                                        ? AppColors.primaryDark
                                        : AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: IndexedStack(
                        index: safeIndex,
                        children: destinos.map((d) => d.screen).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            title: const EcoBrandLogo(
              showSubtitle: false,
              iconSize: 24,
              titleSize: 19,
            ),
            actions: [
              if (_perfil.isConsultorOuAdmin)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _perfil.isAdmin ? 'SuperAdmin' : 'Consultor',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: AppColors.border),
            ),
          ),
          body: IndexedStack(
            index: safeIndex,
            children: destinos.map((d) => d.screen).toList(),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: BottomNavigationBar(
              currentIndex: safeIndex,
              onTap: _selectTab,
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.surface,
              selectedItemColor: AppColors.primaryDark,
              unselectedItemColor: AppColors.textSecondary,
              selectedLabelStyle: GoogleFonts.inter(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: GoogleFonts.inter(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
              items: destinos
                  .map(
                    (d) => BottomNavigationBarItem(
                      icon: Icon(d.icon),
                      activeIcon: Icon(d.activeIcon),
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}
