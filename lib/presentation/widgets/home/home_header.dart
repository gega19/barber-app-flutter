import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../cubit/auth/auth_cubit.dart';

class HomeHeader extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  const HomeHeader({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) => HomeIntro(
      name: state is AuthAuthenticated
          ? state.user.name.split(' ').first
          : null,
      searchController: searchController,
      onSearchChanged: onSearchChanged,
    ),
  );
}

class HomeIntro extends StatelessWidget {
  final String? name;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  const HomeIntro({
    super.key,
    this.name,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset('assets/logo.png', width: 34, height: 34),
            ),
            const SizedBox(width: 10),
            const Text(
              'bartop',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -.5,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.content_cut_rounded,
              size: 18,
              color: AppColors.primaryGold,
            ),
            const SizedBox(width: 6),
            const Text(
              'A tu estilo',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          name == null
              ? 'Tu próximo corte empieza aquí'
              : 'Hola, $name. Encuentra tu próximo corte',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 6),
        const Text(
          'Encuentra tu estilo.',
          style: TextStyle(
            fontSize: 30,
            height: 1.15,
            letterSpacing: -1.1,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Nombre, especialidad o ubicación',
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.textSecondary,
            ),
            filled: true,
            fillColor: AppColors.backgroundCard,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
          ),
        ),
      ],
    ),
  );
}
