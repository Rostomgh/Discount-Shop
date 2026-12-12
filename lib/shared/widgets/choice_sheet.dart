import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constant/theme/colors.dart';
import '../utils/functions.dart';
import '../utils/localization/app_ localization.dart';
import 'fade_slide_in.dart';
import 'pulsing.dart';
import 'status_message.dart';

/// A list to choose from in a bottom sheet (a category, a product...);
/// pops with the chosen item. The items are loaded when it opens, and again
/// with Retry after an error.
class ChoiceSheet<T> extends StatefulWidget {
  const ChoiceSheet({
    super.key,
    required this.title,
    required this.load,
    required this.label,
    required this.isSelected,
    required this.errorTitle,
    required this.emptyTitle,
    this.subtitle,
    this.leading,
    this.emptySubtitle,
    this.searchable = false,
  });

  final String title;
  final Future<List<T>> Function() load;
  final String Function(T item) label;
  final bool Function(T item) isSelected;

  /// A second line under the label, e.g. a price.
  final String? Function(T item)? subtitle;

  /// Shown before the label, e.g. a photo.
  final Widget Function(T item)? leading;
  final String errorTitle;
  final String emptyTitle;
  final String? emptySubtitle;

  /// Adds a search field above long lists.
  final bool searchable;

  /// Opens the sheet; null when it's closed without a choice.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Future<List<T>> Function() load,
    required String Function(T item) label,
    required bool Function(T item) isSelected,
    required String errorTitle,
    required String emptyTitle,
    String? Function(T item)? subtitle,
    Widget Function(T item)? leading,
    String? emptySubtitle,
    bool searchable = false,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => ChoiceSheet<T>(
        title: title,
        load: load,
        label: label,
        isSelected: isSelected,
        errorTitle: errorTitle,
        emptyTitle: emptyTitle,
        subtitle: subtitle,
        leading: leading,
        emptySubtitle: emptySubtitle,
        searchable: searchable,
      ),
    );
  }

  @override
  State<ChoiceSheet<T>> createState() => _ChoiceSheetState<T>();
}

class _ChoiceSheetState<T> extends State<ChoiceSheet<T>> {
  late Future<List<T>> _items = widget.load();
  String _query = '';

  /// Long lists get a search field.
  static const _searchFrom = 8;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return SafeArea(
      child: Padding(
        // Keeps the search field above the keyboard.
        padding: EdgeInsets.fromLTRB(
          20.w,
          12.h,
          20.w,
          16.h + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.boxBorder,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 12.h),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: FutureBuilder<List<T>>(
                future: _items,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return SingleChildScrollView(
                      child: StatusMessage(
                        icon: Icons.cloud_off_outlined,
                        title: widget.errorTitle,
                        subtitle: errorMessage(context, snapshot.error!),
                        action: TextButton(
                          onPressed: () =>
                              setState(() => _items = widget.load()),
                          child: Text(t('retry')),
                        ),
                      ),
                    );
                  }
                  final items = snapshot.data;
                  if (items == null) return const _Skeleton();
                  if (items.isEmpty) {
                    return SingleChildScrollView(
                      child: StatusMessage(
                        icon: Icons.inbox_outlined,
                        title: widget.emptyTitle,
                        subtitle: widget.emptySubtitle,
                      ),
                    );
                  }

                  final query = _query.trim().toLowerCase();
                  final shown = query.isEmpty
                      ? items
                      : items
                            .where(
                              (item) => widget
                                  .label(item)
                                  .toLowerCase()
                                  .contains(query),
                            )
                            .toList();
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.searchable && items.length >= _searchFrom)
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: _SearchField(
                            onChanged: (text) => setState(() => _query = text),
                          ),
                        ),
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: shown.length,
                          itemBuilder: (context, i) {
                            final item = shown[i];
                            return FadeSlideIn(
                              delay: Duration(milliseconds: 40 * i.clamp(0, 8)),
                              child: _ChoiceTile(
                                label: widget.label(item),
                                subtitle: widget.subtitle?.call(item),
                                leading: widget.leading?.call(item),
                                selected: widget.isSelected(item),
                                onTap: () => Navigator.pop(context, item),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 15.sp),
      decoration: InputDecoration(
        isDense: true,
        hintText: AppLocalization.translateKey(context, 'search'),
        hintStyle: TextStyle(color: AppColors.hint, fontSize: 15.sp),
        prefixIcon: Icon(Icons.search, color: AppColors.icon, size: 20.w),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
  });

  final String label;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.symmetric(vertical: 3.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: selected ? AppColors.chipBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, SizedBox(width: 12.w)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontSize: 16.sp,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 22.w,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gray pulsing rows while the items load.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Pulsing(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 4; i++)
            Container(
              height: 46.h,
              margin: EdgeInsets.symmetric(vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
        ],
      ),
    );
  }
}
