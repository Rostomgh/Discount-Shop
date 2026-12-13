import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/choice_sheet.dart';
import '../../../shared/widgets/fade_slide_in.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/store_setup_card.dart';
import '../logic/profile_cubit.dart';
import '../model/business_category_model.dart';
import '../model/shop_model.dart';
import '../model/shop_update_model.dart';
import '../widget/read_only_notice.dart';
import '../widget/store_form.dart';
import '../widget/store_hero.dart';

/// The store's details (GET store/shops/{shop}), which the partner can
/// change (PUT) along with its logo when they may manage the profile.
/// Opened from the profile once the store is loaded, or at a missing setup
/// step from the home tab's setup card.
class StoreInformationScreen extends StatefulWidget {
  const StoreInformationScreen({super.key, this.step});

  /// A missing setup step to go to at once (e.g. "public_phone"), tapped
  /// on the home tab's setup card.
  final String? step;

  @override
  State<StoreInformationScreen> createState() => _StoreInformationScreenState();
}

class _StoreInformationScreenState extends State<StoreInformationScreen> {
  final _formKey = GlobalKey<FormState>();

  /// The store as it was when the page opened; the fields start from it.
  late final ProfileLoaded _opened =
      context.read<ProfileCubit>().state as ProfileLoaded;
  ShopModel get _saved => _opened.shop;

  late final _name = TextEditingController(text: _saved.name);
  late final _description = TextEditingController(
    text: _saved.description ?? '',
  );
  late final _phone = TextEditingController(text: _saved.publicPhone ?? '');
  late final _email = TextEditingController(text: _saved.publicEmail ?? '');
  late final _website = TextEditingController(text: _saved.website ?? '');
  late final _controllers = [_name, _description, _phone, _email, _website];
  late BusinessCategoryModel? _category = _saved.businessCategory;

  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();

  /// The server's error for each field, shown until it's edited.
  Map<String, String> _serverErrors = const {};
  String? _categoryError;

  /// Fields are checked while typing once the partner tried to save.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _saving = false;

  /// A logo just picked, shown while it's sent and after.
  String? _pickedLogo;
  bool _uploading = false;

  bool get _canEdit => _opened.access.canEditProfile;

  bool get _canManageBranches => switch (context.read<ProfileCubit>().state) {
    ProfileLoaded(:final access) => access.canManageBranches,
    _ => _opened.access.canManageBranches,
  };

  String t(String key) => AppLocalization.translateKey(context, key);

  static String? _orNull(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  ShopUpdateModel get _edited => ShopUpdateModel(
    name: _name.text.trim(),
    description: _orNull(_description.text),
    businessCategoryId: _category?.id,
    publicPhone: _orNull(normalizePhone(_phone.text)),
    publicEmail: _orNull(_email.text),
    website: _orNull(normalizeWebsite(_website.text)),
  );

  bool get _changed {
    final edited = _edited;
    return edited.name != _saved.name.trim() ||
        edited.description != _saved.description?.trim() ||
        edited.businessCategoryId != _saved.businessCategory?.id ||
        edited.publicPhone != _saved.publicPhone ||
        edited.publicEmail != _saved.publicEmail ||
        edited.website != _saved.website;
  }

  @override
  void initState() {
    super.initState();
    // Rebuild so the Save button appears once something changes.
    for (final controller in _controllers) {
      controller.addListener(_onTextChanged);
    }
    // A step tapped on the home tab: its field, the category list or the
    // branch pages, as if it was tapped here.
    final step = widget.step;
    if (step != null && _canEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onStepTap(step);
      });
    }
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    _nameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  /// Hides the server's error on [field] once the partner changes it.
  void _clearServerError(String field) {
    if (!_serverErrors.containsKey(field)) return;
    setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();

    final categoryMissing = _category == null;
    setState(
      () => _categoryError = categoryMissing ? t('choose_category') : null,
    );
    if (!_formKey.currentState!.validate() || categoryMissing) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      showToast(context, t('check_fields'), type: ToastificationType.error);
      return;
    }

    setState(() => _saving = true);
    try {
      await context.read<ProfileCubit>().updateShop(_edited);
      if (!mounted) return;
      showToast(context, t('store_updated'));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (e is ApiException && e.fieldErrors.isNotEmpty) {
          _serverErrors = e.fieldErrors;
          _autovalidateMode = AutovalidateMode.onUserInteraction;
        }
      });
      showErrorToast(context, e);
    }
  }

  /// Picks a picture and sends it at once: the logo is saved on its own.
  Future<void> _pickLogo() async {
    // The API takes pictures up to 2048 px; a logo needs much less.
    final path = await pickGalleryImage(maxWidth: 1024, maxHeight: 1024);
    if (path == null || !mounted) return;

    setState(() {
      _pickedLogo = path;
      _uploading = true;
    });
    try {
      await context.read<ProfileCubit>().uploadLogo(path);
      if (mounted) showToast(context, t('logo_updated'));
    } catch (e) {
      if (!mounted) return;
      setState(() => _pickedLogo = null);
      showErrorToast(context, e);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _pickCategory() async {
    final picked = await ChoiceSheet.show<BusinessCategoryModel>(
      context,
      title: t('business_category'),
      load: context.read<ProfileCubit>().businessCategories,
      label: (category) => category.name,
      isSelected: (category) => category.id == _category?.id,
      errorTitle: t('categories_load_error'),
      emptyTitle: t('no_categories'),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _category = picked;
      _categoryError = null;
      _serverErrors = Map.of(_serverErrors)..remove('business_category_id');
    });
  }

  /// Takes the partner to the field of a missing setup step.
  void _onStepTap(String step) {
    switch (step) {
      case 'name':
        _nameFocus.requestFocus();
      case 'public_phone':
        _phoneFocus.requestFocus();
      case 'business_category_id':
        _pickCategory();
      case 'active_branch' when _canManageBranches:
        // Inactive branches are turned on from the branch list.
        final hasBranches = switch (context.read<ProfileCubit>().state) {
          ProfileLoaded(:final branches) => branches.isNotEmpty,
          _ => false,
        };
        Navigator.pushNamed(
          context,
          hasBranches ? Routes.changeBranch : Routes.addBranch,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // The latest store: the logo changes as soon as it's uploaded.
    final shop = context.select(
      (ProfileCubit cubit) => switch (cubit.state) {
        ProfileLoaded(:final shop) => shop,
        _ => _saved,
      },
    );
    final showSave = _canEdit && _changed;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 10.h),
              PageHeader(
                title: t('store_information'),
                subtitle: t('store_information_subtitle'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24.w, 26.h, 24.w, 16.h),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autovalidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StoreHero(
                          shop: shop,
                          localPhoto: _pickedLogo,
                          uploading: _uploading,
                          onEditLogo: _canEdit ? _pickLogo : null,
                        ),
                        // Hidden for good once members can see the store.
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          child: shop.setup.isPublic
                              ? const SizedBox(width: double.infinity)
                              : Padding(
                                  padding: EdgeInsets.only(top: 24.h),
                                  child: FadeSlideIn(
                                    delay: const Duration(milliseconds: 120),
                                    child: StoreSetupCard(
                                      setup: shop.setup,
                                      onStepTap: _canEdit ? _onStepTap : null,
                                      canAddBranch: _canManageBranches,
                                    ),
                                  ),
                                ),
                        ),
                        if (!_canEdit) ...[
                          SizedBox(height: 20.h),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 160),
                            child: ReadOnlyNotice(status: shop.status),
                          ),
                        ],
                        SizedBox(height: 28.h),
                        StoreForm(
                          nameController: _name,
                          descriptionController: _description,
                          phoneController: _phone,
                          emailController: _email,
                          websiteController: _website,
                          nameFocus: _nameFocus,
                          phoneFocus: _phoneFocus,
                          category: _category,
                          onPickCategory: _pickCategory,
                          categoryError: _categoryError,
                          serverErrors: _serverErrors,
                          onChanged: _clearServerError,
                          enabled: _canEdit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Slides in once something changed.
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 12.h),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: showSave
                      ? GradientButton(
                          text: t('save_changes'),
                          isLoading: _saving,
                          onPressed: _save,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
