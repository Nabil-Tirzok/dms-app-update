import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/collection_filter.dart';
import 'package:dms_app/models/invoice_info.dart';
import 'package:dms_app/models/payment_journal.dart';
import 'package:dms_app/models/register_payment.dart';
import 'package:dms_app/pages/collection/collection_success.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/collection_provider.dart';
import 'package:dms_app/providers/partnerlist_provider.dart';
import 'package:dms_app/repositories/collection_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/api_exception.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/dotted_image_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class CollectionEntry extends ConsumerStatefulWidget {
  const CollectionEntry({super.key});

  @override
  ConsumerState<CollectionEntry> createState() => _CollectionEntryState();
}

class _CollectionEntryState extends ConsumerState<CollectionEntry> {
  final Map<int, TextEditingController> _amountController = {};
  final Map<int, FocusNode> _amountFocusNodes = {};
  final Map<int, GlobalKey> _itemKeys = {};
  final Map<int, XFile> _images = {};
  final TextEditingController _noteController = TextEditingController();
  final FocusNode _noteFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  PaymentJournal? _selectedPaymentJournal;

  bool _isLoading = false;
  double _initialTotalDue = 0;
  double _remainingDue = 0;
  bool _showScrollHint = false;
  bool _isScrolledDown = false;
  bool _hasMoreContent = false;
  bool _hasCheckedScrollability = false;
  bool _isKeyboardVisible = false;
  int? _focusedItemId;

  @override
  void initState() {
    super.initState();
    _initialTotalDue = ref.read(registerPaymentProvider).totalDueAmount ?? 0;
    _remainingDue = _initialTotalDue;
    _scrollController.addListener(_handleScroll);
    _noteFocusNode.addListener(_handleNoteFocus);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScrollability();
    });
  }

  void _handleNoteFocus() {
    if (_noteFocusNode.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _noteFocusNode.hasFocus) {
          setState(() => _focusedItemId = null);
        }
      });
    }
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.offset > 30 && _showScrollHint) {
      setState(() => _showScrollHint = false);
    }

    final shouldShowShadow = _scrollController.offset > 20;
    if (shouldShowShadow != _isScrolledDown) {
      setState(() => _isScrolledDown = shouldShowShadow);
    }

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final hasMore = (maxScroll - currentScroll) > 50;
    if (hasMore != _hasMoreContent) {
      setState(() => _hasMoreContent = hasMore);
    }
  }

  void _checkScrollability() {
    if (!mounted || !_scrollController.hasClients || _hasCheckedScrollability)
      return;

    final isScrollable = _scrollController.position.maxScrollExtent > 10;
    setState(() {
      _hasCheckedScrollability = true;
      if (isScrollable) {
        _showScrollHint = true;
        _hasMoreContent = true;
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted && _showScrollHint) {
            setState(() => _showScrollHint = false);
          }
        });
      }
    });
  }

  void _scrollToItem(int itemId) {
    final itemKey = _itemKeys[itemId];
    if (itemKey?.currentContext == null) return;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      final context = itemKey!.currentContext;
      if (context == null) return;

      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox == null) return;

      final itemPosition = renderBox.localToGlobal(Offset.zero).dy;
      final itemHeight = renderBox.size.height;
      final screenHeight = MediaQuery.of(this.context).size.height;
      final keyboardHeight = MediaQuery.of(this.context).viewInsets.bottom;

      // Calculate visible area (screen minus keyboard)
      final visibleHeight = screenHeight - keyboardHeight;

      // Scroll if item is hidden by keyboard
      if (itemPosition + itemHeight > visibleHeight - 20) {
        final currentScroll = _scrollController.offset;
        final neededScroll = (itemPosition + itemHeight) - visibleHeight + 40;

        _scrollController.animateTo(
          currentScroll + neededScroll,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<List<PaymentInfo>> _configurePaymentRegister() async {
    List<PaymentInfo> paymentInfos = [];

    for (var entry in _amountController.entries) {
      final invoiceId = entry.key;
      final controller = entry.value;
      final amount = double.tryParse(controller.text);

      if (amount == null || amount <= 0) continue;

      final imageFile = _images[invoiceId];

      paymentInfos.add(
        PaymentInfo(
          invoiceId: invoiceId,
          paidAmount: amount,
          image: imageFile != null ? await imageToBase64(imageFile) : null,
          imageName: imageFile?.name,
          journalId: _selectedPaymentJournal?.id,
        ),
      );
    }

    return paymentInfos;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _noteFocusNode.dispose();
    for (final c in _amountController.values) {
      c.dispose();
    }
    for (final f in _amountFocusNodes.values) {
      f.dispose();
    }
    _noteController.dispose();
    super.dispose();
  }

  void _recalculateRemainingDue() {
    double totalEntered = 0;
    for (final controller in _amountController.values) {
      final value = double.tryParse(controller.text) ?? 0;
      totalEntered += value;
    }
    setState(() {
      _remainingDue = (_initialTotalDue - totalEntered).clamp(
        0,
        double.infinity,
      );
    });
  }

  TextEditingController _getAmountController(int key) {
    return _amountController.putIfAbsent(key, () => TextEditingController());
  }

  FocusNode _getAmountFocusNode(int key) {
    return _amountFocusNodes.putIfAbsent(key, () {
      final node = FocusNode();
      node.addListener(() {
        if (node.hasFocus) {
          if (_focusedItemId != key) {
            setState(() => _focusedItemId = key);
          }
          _scrollToItem(key);
        } else {
          if (_focusedItemId == key) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _focusedItemId == key && !node.hasFocus) {
                setState(() => _focusedItemId = null);
              }
            });
          }
        }
      });
      return node;
    });
  }

  GlobalKey _getItemKey(int key) {
    return _itemKeys.putIfAbsent(key, () => GlobalKey());
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final paymentRegisterState = ref.watch(registerPaymentProvider);
    final paymentJournalsAsync = ref.watch(paymentJournalProvider);
    final itemCount = paymentRegisterState.invoices?.length ?? 0;

    // Detect keyboard visibility
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    _isKeyboardVisible = keyboardHeight > 0;

    if (!_hasCheckedScrollability) {
      Future.delayed(const Duration(milliseconds: 100), _checkScrollability);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.collectionEntry,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      backgroundColor: themeData.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards - Hide when keyboard is visible
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _isKeyboardVisible ? 0 : null,
              child: AnimatedOpacity(
                opacity: _isKeyboardVisible ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: _isKeyboardVisible
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildSummaryCard(
                                icon: Icon(
                                  Icons.receipt_long,
                                  color: colorScheme.primary,
                                ),
                                bgColor: colorScheme.surface,
                                label: Text(
                                  appText.invoices,
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: colorScheme.secondaryFixedDim,
                                  ),
                                ),
                                title: Text(
                                  appText.selected,
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: colorScheme.secondaryFixedDim,
                                  ),
                                ),
                                amountValue: itemCount.toDouble(),
                                amountValueColor:
                                    colorScheme.onSecondaryContainer,
                                delay: 0.0,
                                colorScheme: colorScheme,
                                textTheme: textTheme,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildSummaryCard(
                                icon: Icon(
                                  Icons.account_balance_wallet,
                                  color: colorScheme.surface,
                                ),
                                bgColor: colorScheme.primary,
                                label: Text(
                                  appText.outstanding,
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: colorScheme.surface,
                                  ),
                                ),
                                title: Text(
                                  appText.totalDue,
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: colorScheme.surface,
                                  ),
                                ),
                                amountValue:
                                    paymentRegisterState.totalDueAmount ?? 0,
                                amountValueColor: colorScheme.surface,
                                valuePrefix: "৳ ",
                                delay: 0.0,
                                colorScheme: colorScheme,
                                textTheme: textTheme,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),

            if (!_isKeyboardVisible) const SizedBox(height: 15),

            // Section header - Hide when keyboard is visible
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _isKeyboardVisible ? 0 : null,
              child: AnimatedOpacity(
                opacity: _isKeyboardVisible ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: _isKeyboardVisible
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          children: [
                            Text(
                              appText.amountReceived,
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.secondaryFixedDim,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "$itemCount ${appText.item}",
                                style: textTheme.bodySmall!.copyWith(
                                  color: colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),

            if (!_isKeyboardVisible) const SizedBox(height: 10),

            // Scrollable invoice list
            Expanded(
              child: Stack(
                children: [
                  Scrollbar(
                    controller: _scrollController,
                    thickness: 4,
                    radius: const Radius.circular(8),
                    thumbVisibility: true,
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: EdgeInsets.fromLTRB(
                        15,
                        _isKeyboardVisible ? 10 : 0,
                        15,
                        15,
                      ),
                      itemCount: itemCount,
                      itemBuilder: (context, index) => _buildCollectionItem(
                        key: _getItemKey(
                          paymentRegisterState.invoices![index].id!,
                        ),
                        id: paymentRegisterState.invoices![index].id!,
                        ref: paymentRegisterState.invoices?[index].reference,
                        orderId: paymentRegisterState
                            .invoices?[index]
                            .sourceDocument,
                        due: paymentRegisterState
                            .invoices?[index]
                            .amountResidual,
                        paymentInfo: paymentRegisterState.paymentMap?[index],
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                        appText: appText,
                      ),
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                    ),
                  ),

                  if (_isScrolledDown && !_isKeyboardVisible)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: Container(
                          height: 20,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                themeData.scaffoldBackgroundColor,
                                themeData.scaffoldBackgroundColor.withAlpha(0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  if (!_isKeyboardVisible)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: _hasMoreContent ? 40 : 30,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                themeData.scaffoldBackgroundColor,
                                themeData.scaffoldBackgroundColor.withAlpha(0),
                              ],
                            ),
                          ),
                          child: _hasMoreContent
                              ? Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(3, (index) {
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            left: index > 0 ? 4 : 0,
                                          ),
                                          child: Container(
                                            width: 4,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: colorScheme.primary
                                                  .withAlpha(
                                                    (0.5 * 255).round(),
                                                  ),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),

                  if (_showScrollHint && _hasMoreContent && !_isKeyboardVisible)
                    Positioned(
                      bottom: 50,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey(_showScrollHint),
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutBack,
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: value.clamp(0.0, 1.0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colorScheme.primary.withAlpha(
                                          (0.4 * 255).round(),
                                        ),
                                        blurRadius: 16,
                                        spreadRadius: 2,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.arrow_downward_rounded,
                                        color: colorScheme.onPrimary,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        appText.scrollToSeeMore,
                                        style: textTheme.bodySmall!.copyWith(
                                          color: colorScheme.onPrimary,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_downward_rounded,
                                        color: colorScheme.onPrimary,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Bottom fixed section - Minimize when keyboard is visible
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                color: themeData.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.05 * 255).round()),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(
                15,
                _isKeyboardVisible ? 8 : 15,
                15,
                _isKeyboardVisible ? 8 : 15,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Remaining Due - Always visible
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.red.shade600.withAlpha((.05 * 255).round()),
                      borderRadius: BorderRadius.circular(
                        _isKeyboardVisible ? 12 : 20,
                      ),
                      border: Border.all(color: Colors.red.shade600, width: 1),
                      boxShadow: _isKeyboardVisible
                          ? []
                          : [
                              BoxShadow(
                                color: Colors.black.withAlpha(
                                  (0.08 * 255).round(),
                                ),
                                blurRadius: 12,
                                spreadRadius: 1,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: _isKeyboardVisible ? 6 : 4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.pending,
                          color: Colors.red.shade800,
                          size: _isKeyboardVisible ? 18 : 24,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            appText.remainingDue,
                            style: textTheme.bodyMedium!.copyWith(
                              color: Colors.red.shade800,
                              fontSize: _isKeyboardVisible ? 13 : null,
                            ),
                          ),
                        ),
                        Text(
                          "৳ ${_remainingDue.toStringAsFixed(0)}",
                          style: textTheme.bodyMedium!.copyWith(
                            color: Colors.red.shade900,
                            fontWeight: FontWeight.w600,
                            fontSize: _isKeyboardVisible ? 14 : null,
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                    ),
                  ),

                  // Always show remarks field (critical fix)
                  const SizedBox(height: 15),
                  Text(
                    appText.paymentMethod,
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  paymentJournalsAsync.when(
                    loading: () => SizedBox(
                      height: 48,
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    error: (err, st) => DropdownButtonFormField<String>(
                      value: _selectedPaymentJournal?.code,
                      items: [],
                      onChanged: null,
                      decoration: InputDecoration(
                        hintText: 'Failed to load payment methods',
                        filled: true,
                        fillColor: colorScheme.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    data: (journals) {
                      final items = [
                        DropdownMenuItem<PaymentJournal?>(
                          value: null,
                          child: Text(
                            appText.selectPaymentMethod,
                            style: textTheme.bodyMedium!.copyWith(
                              color: colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ...journals.map(
                          (j) => DropdownMenuItem<PaymentJournal>(
                            value: j,
                            child: Text(j.name ?? j.code ?? '-'),
                          ),
                        ),
                      ];

                      return DropdownButtonFormField<PaymentJournal?>(
                        initialValue: _selectedPaymentJournal,
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                        items: items,
                        onChanged: (val) {
                          setState(() {
                            _selectedPaymentJournal = val;
                          });
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: colorScheme.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: _isKeyboardVisible ? 10 : 20),

                  Text(
                    appText.remarksOptional,
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    minLines: 2,
                    maxLines: 3,
                    focusNode: _noteFocusNode,
                    keyboardType: TextInputType.multiline,
                    style: TextStyle(color: colorScheme.tertiaryFixed),
                    controller: _noteController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: colorScheme.surface,
                      hintText: appText.addAdditionalNotes,
                      hintStyle: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: colorScheme.tertiaryFixed.withAlpha(80),
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: colorScheme.tertiaryFixed,
                          width: 2,
                        ),
                      ),
                    ),
                  ),

                  // Only hide BUTTON when keyboard is visible
                  if (!_isKeyboardVisible) ...[
                    const SizedBox(height: 15),
                    AppButton(
                      label: "${appText.confirmCollection}  ➔",
                      onPressed: () async {
                        setState(() {
                          _isLoading = true;
                        });
                        try {
                          List<PaymentInfo> paymentInfos =
                              await _configurePaymentRegister();
                          if (paymentInfos.isEmpty) {
                            setState(() {
                              _isLoading = false;
                            });
                            CustomSnackBar.showWarning(
                              context,
                              appText.addInvoiceRequired,
                            );
                            return;
                          }

                          if (_selectedPaymentJournal == null ||
                              _selectedPaymentJournal!.id == null) {
                            setState(() {
                              _isLoading = false;
                            });
                            CustomSnackBar.showWarning(
                              context,
                              appText.selectPaymentMethodRequired,
                            );
                            return;
                          }

                          Map<String, dynamic> paymentInfosJson = PaymentInfo()
                              .toRegisterPaymentApiJson(
                                paymentInfos: paymentInfos,
                                memo: _noteController.text,
                              );
                          final res = await CollectionRepo().registerPayment(
                            ref.read(authProvider).token,
                            paymentInfosJson,
                          );
                          final data = res["data"];
                          final List<String> invoiceReferences =
                              (data["payment_details"] as List)
                                  .map((e) => e["invoice_reference"] as String)
                                  .toList();
                          CustomSnackBar.showSuccess(
                            context,
                            appText.paymentSuccess,
                          );

                          // Only reset on success
                          ref.read(registerPaymentProvider.notifier).reset();
                          ref.read(collectionFilterProvider.notifier).state =
                              CollectionFilter.initial();
                          ref
                              .read(invoiceSummaryProvider.notifier)
                              .state = InvoiceSummary(
                            totalPaidAmount: 0.0,
                            totalRemainingDue: 0.0,
                          );
                          ref.invalidate(invoiceListProvider);
                          ref.invalidate(distributorFilterProvider);

                          Navigator.of(context).push(
                            ScaleRoute(
                              page: CollectionSuccessful(
                                receiptNo: data["payment_reference"],
                                partnerName:
                                    paymentRegisterState.partner?.shopName,
                                paymentMethod: paymentRegisterState
                                    .paymentMethod
                                    ?.displayValue,
                                referenceNos: invoiceReferences,
                                paymentDate: DateTime.now(),
                                totalAmountCollected: data["total_amount_paid"],
                              ),
                            ),
                          );
                        } on ApiException catch (e) {
                          CustomSnackBar.showError(context, e.message);
                          Navigator.of(
                            context,
                          ).popUntil((route) => route.isFirst);

                          // Reset on API error as well
                          ref.read(registerPaymentProvider.notifier).reset();
                          ref.read(collectionFilterProvider.notifier).state =
                              CollectionFilter.initial();
                          ref
                              .read(invoiceSummaryProvider.notifier)
                              .state = InvoiceSummary(
                            totalPaidAmount: 0.0,
                            totalRemainingDue: 0.0,
                          );
                          ref.invalidate(invoiceListProvider);
                        } catch (_) {
                          CustomSnackBar.showError(
                            context,
                            appText.somethingWentWrong,
                          );
                          Navigator.of(
                            context,
                          ).popUntil((route) => route.isFirst);

                          ref.read(registerPaymentProvider.notifier).reset();
                          ref.read(collectionFilterProvider.notifier).state =
                              CollectionFilter.initial();
                          ref
                              .read(invoiceSummaryProvider.notifier)
                              .state = InvoiceSummary(
                            totalPaidAmount: 0.0,
                            totalRemainingDue: 0.0,
                          );
                          ref.invalidate(invoiceListProvider);
                        } finally {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      },
                      loading: _isLoading,
                      loaderColor: colorScheme.primary,
                      bgColor: colorScheme.primary,
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectionItem({
    required Key key,
    required int id,
    String? ref,
    String? orderId,
    double? due,
    PaymentInfo? paymentInfo,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AppLocalizations appText,
  }) {
    return Container(
      key: key,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _focusedItemId == id
              ? colorScheme.primary.withAlpha((0.5 * 255).round())
              : colorScheme.outlineVariant.withAlpha((0.5 * 255).round()),
          width: _focusedItemId == id ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.04 * 255).round()),
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  ref ?? "-",
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                orderId ?? "-",
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer.withAlpha(
                    (0.6 * 255).round(),
                  ),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 14,
                color: Colors.orange.shade700,
              ),
              const SizedBox(width: 4),
              Text(
                due != null ? "৳${IntlUtils.formatIndian(due)}" : "-",
                style: textTheme.bodySmall!.copyWith(
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  height: 46,
                  hint: "৳ ${appText.enterAmount}",
                  hintColor: colorScheme.secondaryFixedDim,
                  textColor: colorScheme.onSecondaryContainer,
                  controller: _getAmountController(id),
                  focusNode: _getAmountFocusNode(id),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => _recalculateRemainingDue(),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 46,
                width: 46,
                child: DottedCameraButton(
                  onImagePicked: (image) async {
                    setState(() {
                      if (image == null) {
                        _images.remove(id);
                      } else {
                        _images[id] = image;
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required Icon icon,
    required Color bgColor,
    required Text label,
    required Text title,
    required double amountValue,
    required Color amountValueColor,
    required double delay,
    String? valuePrefix = "",
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.06 * 255).round()),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [icon, const SizedBox(width: 5), title]),
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: amountValue),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutExpo,
                builder: (context, animatedValue, child) {
                  final formattedAmount = animatedValue
                      .toInt()
                      .toString()
                      .replaceAllMapped(
                        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                        (Match m) => '${m[1]},',
                      );
                  return Text(
                    "$valuePrefix$formattedAmount",
                    style: textTheme.titleLarge!.copyWith(
                      color: amountValueColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              label,
            ],
          ),
        ),
      ),
    );
  }
}
