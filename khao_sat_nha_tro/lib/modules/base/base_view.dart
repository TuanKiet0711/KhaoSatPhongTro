import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/size_config.dart';

class BaseView extends StatelessWidget {
  final Widget child;
  final RxBool? loading;
  final bool hasWrapper;
  final String? appBarTitle;
  final List<Widget>? actions;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Future<void> Function()? onRefresh;
  final Color? backgroundColor;
  final bool useSafeArea;

  const BaseView({
    super.key,
    required this.child,
    this.loading,
    this.hasWrapper = false,
    this.appBarTitle,
    this.actions,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.onRefresh,
    this.backgroundColor,
    this.useSafeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    Widget body = child;
    if (onRefresh != null) {
      body = RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: onRefresh!,
        child: body,
      );
    }

    if (useSafeArea) {
      body = SafeArea(child: body);
    }

    final content = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: body,
    );

    if (!hasWrapper) {
      return content;
    }

    return Scaffold(
      backgroundColor: backgroundColor ?? AppColors.background,
      appBar: appBar ??
          (appBarTitle != null
              ? AppBar(
                  title: Text(
                    appBarTitle!,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  actions: actions,
                )
              : null),
      body: content,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
