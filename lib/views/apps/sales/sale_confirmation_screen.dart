import 'package:foodly/helpers/extensions/string.dart';
import 'package:flutter/material.dart';
import 'package:foodly/widgets/gesboutik/gb_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart' hide Trans;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:foodly/helpers/theme/app_theme.dart';
import 'package:foodly/models/sale_model.dart';
import 'package:foodly/controller/apps/dashboard/dashboard_controller.dart';
import 'package:foodly/controller/apps/sales/new_sale_controller.dart';
import 'package:foodly/controller/layouts/main_shell_controller.dart';

class SaleConfirmationScreen extends StatefulWidget {
  final SaleModel sale;

  const SaleConfirmationScreen({super.key, required this.sale});

  @override
  State<SaleConfirmationScreen> createState() => _SaleConfirmationScreenState();
}

class _SaleConfirmationScreenState extends State<SaleConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _checkScale;
  late final Animation<double> _contentFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _checkScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.elasticOut),
    );
    _contentFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _backToShell({required int tab}) {
    Navigator.of(context).pop();
    if (Get.isRegistered<MainShellController>()) {
      Get.find<MainShellController>().changeTab(tab);
    }
    if (Get.isRegistered<NewSaleController>()) {
      Get.find<NewSaleController>().loadProducts();
    }
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().loadDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sale = widget.sale;
    final primary = AppTheme.theme.colorScheme.primary;
    final c = context.gb;
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          // Bandeau de réussite : dégradé, halos, coche qui rebondit.
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            padding: EdgeInsets.fromLTRB(24.w, top + 36.h, 24.w, 34.h),
            decoration: BoxDecoration(
              gradient: sale.isCredit
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xffF59E0B), Color(0xffB45309)])
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                          Color(0xff1DB954),
                          Color(0xff0B6B3A),
                          Color(0xff064E2B)
                        ]),
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(40.r)),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Positioned(
                  right: -80.w,
                  top: -90.h,
                  child: Container(
                    width: 220.w,
                    height: 220.w,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08)),
                  ),
                ),
                Column(
                  children: [
                    ScaleTransition(
                      scale: _checkScale,
                      child: Container(
                        width: 92.w,
                        height: 92.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 24,
                                offset: const Offset(0, 10)),
                          ],
                        ),
                        child: Icon(LucideIcons.check,
                            color: sale.isCredit
                                ? const Color(0xffB45309)
                                : GbColors.brandDeep,
                            size: 46.sp),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    FadeTransition(
                      opacity: _contentFade,
                      child: Column(
                        children: [
                          Text('sale_saved'.tr(),
                              style: TextStyle(
                                  fontSize: 23.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                          SizedBox(height: 6.h),
                          Text(sale.numeroVente,
                              style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Colors.white.withOpacity(0.85))),
                          if (sale.isCredit) ...[
                            SizedBox(height: 12.h),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 14.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.22),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'credit_borrower'
                                    .trp({'name': sale.clientNom ?? '—'}),
                                style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 16.h),
                child: Column(
                  children: [
                    Flexible(
                      child: FadeTransition(
                        opacity: _contentFade,
                        child: SlideTransition(
                          position: Tween<Offset>(
                                  begin: const Offset(0, 0.08),
                                  end: Offset.zero)
                              .animate(_contentFade),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18.w),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(22.r),
                              border: Border.all(color: c.border),
                              boxShadow: c.shadow,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: ListView(
                                    shrinkWrap: true,
                                    padding: EdgeInsets.zero,
                                    children: [
                                      for (final item in sale.items)
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 6.h),
                                          child: Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 8.w,
                                                    vertical: 3.h),
                                                decoration: BoxDecoration(
                                                  color: c.fill,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.r),
                                                ),
                                                child: Text(
                                                    '${item.quantite}×',
                                                    style: TextStyle(
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: c.subtext)),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Text(item.product.nom,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                        fontSize: 14.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: c.text)),
                                              ),
                                              Text(
                                                  '${item.sousTotal.toInt()} FCFA',
                                                  style: TextStyle(
                                                      fontSize: 13.5.sp,
                                                      color: c.text)),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Divider(height: 24.h, color: c.border),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('total'.tr(),
                                        style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w700,
                                            color: c.text)),
                                    Text('${sale.montantTotal.toInt()} FCFA',
                                        style: TextStyle(
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.w800,
                                            color: primary)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    FadeTransition(
                      opacity: _contentFade,
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 54.h,
                            child: ElevatedButton(
                              onPressed: () => _backToShell(
                                  tab: MainShellController.saleTab),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r)),
                              ),
                              child: Text('new_sale'.tr(),
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15.sp)),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          SizedBox(
                            width: double.infinity,
                            height: 54.h,
                            child: OutlinedButton(
                              onPressed: () => _backToShell(tab: 0),
                              child: Text('back_home'.tr(),
                                  style: TextStyle(fontSize: 15.sp)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
