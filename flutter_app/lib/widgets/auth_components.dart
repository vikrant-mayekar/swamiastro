import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:swami_astro/theme/app_theme.dart';

/// Shared container styling for elevated rounded ivory/white auth input cards.
class _AuthInputShell extends StatelessWidget {
  final Widget child;
  final String? errorText;
  final bool isFocused;

  const _AuthInputShell({
    required this.child,
    this.errorText,
    this.isFocused = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final borderColor = hasError
        ? AppColors.error
        : isFocused
            ? AppColors.authPrimary
            : AppColors.authBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: AppColors.authWhite,
            borderRadius: BorderRadius.circular(AuthTokens.fieldRadius),
            border: Border.all(
              color: borderColor,
              width: hasError || isFocused ? 1.5 : 1.1,
            ),
            boxShadow: AuthTokens.cardShadow,
          ),
          child: child,
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 5),
            child: Text(
              errorText!,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}

/// Reusable rounded white text input card with floating/inline label and icon.
class CustomTextInput extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextInput({
    super.key,
    this.controller,
    required this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.errorText,
    this.maxLength,
    this.inputFormatters,
  });

  @override
  State<CustomTextInput> createState() => _CustomTextInputState();
}

class _CustomTextInputState extends State<CustomTextInput> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) {
        setState(() => _focused = _focusNode.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthInputShell(
      errorText: widget.errorText,
      isFocused: _focused,
      child: TextField(
        focusNode: _focusNode,
        controller: widget.controller,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        obscureText: widget.obscureText,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        onChanged: widget.onChanged,
        maxLength: widget.maxLength,
        inputFormatters: widget.inputFormatters,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.authText,
        ),
        decoration: InputDecoration(
          filled: false,
          counterText: '',
          labelText: widget.label,
          hintText: widget.hintText,
          labelStyle: TextStyle(
            fontSize: 14,
            color: _focused ? AppColors.authPrimary : AppColors.authSecondaryText,
            fontWeight: FontWeight.w500,
          ),
          floatingLabelStyle: const TextStyle(
            fontSize: 12,
            color: AppColors.authPrimary,
            fontWeight: FontWeight.w600,
          ),
          hintStyle: const TextStyle(
            fontSize: 14,
            color: AppColors.authSecondaryText,
          ),
          prefixIcon: widget.prefixIcon != null
              ? Icon(
                  widget.prefixIcon,
                  size: 20,
                  color: _focused ? AppColors.authPrimary : AppColors.authSecondaryText,
                )
              : null,
          suffixIcon: widget.suffixIcon,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
        ),
      ),
    );
  }
}

/// Password input card with built-in eye visibility toggle.
class PasswordInput extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hintText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  const PasswordInput({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.hintText,
    this.errorText,
    this.onChanged,
    this.textInputAction = TextInputAction.done,
  });

  @override
  State<PasswordInput> createState() => _PasswordInputState();
}

class _PasswordInputState extends State<PasswordInput> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return CustomTextInput(
      controller: widget.controller,
      label: widget.label,
      hintText: widget.hintText,
      prefixIcon: Icons.lock_outline_rounded,
      obscureText: _obscure,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      errorText: widget.errorText,
      suffixIcon: IconButton(
        tooltip: _obscure ? 'Show password' : 'Hide password',
        icon: Icon(
          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          size: 20,
          color: AppColors.authSecondaryText,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }
}

/// Mobile number input card with +91 country selector and 10-digit formatting.
class PhoneNumberInput extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? errorText;
  final String countryCode;
  final ValueChanged<String>? onCountryCodeChanged;
  final ValueChanged<String>? onChanged;

  const PhoneNumberInput({
    super.key,
    required this.controller,
    this.label = 'Enter your Mobile No',
    this.errorText,
    this.countryCode = '+91',
    this.onCountryCodeChanged,
    this.onChanged,
  });

  @override
  State<PhoneNumberInput> createState() => _PhoneNumberInputState();
}

class _PhoneNumberInputState extends State<PhoneNumberInput> {
  static const List<String> _codes = ['+91', '+1', '+44', '+971', '+65'];
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;
  late String _selectedCode;

  @override
  void initState() {
    super.initState();
    _selectedCode = widget.countryCode;
    _focusNode.addListener(() {
      if (mounted) {
        setState(() => _focused = _focusNode.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthInputShell(
      errorText: widget.errorText,
      isFocused: _focused,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 8),
            child: Text(
              widget.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: _focused ? AppColors.authPrimary : AppColors.authSecondaryText,
              ),
            ),
          ),
          Row(
            children: [
              const SizedBox(width: 14),
              Icon(
                Icons.call_outlined,
                size: 19,
                color: _focused ? AppColors.authPrimary : AppColors.authSecondaryText,
              ),
              const SizedBox(width: 8),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCode,
                  isDense: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.authSecondaryText,
                  ),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authText,
                  ),
                  items: _codes
                      .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() => _selectedCode = val);
                    widget.onCountryCodeChanged?.call(val);
                  },
                ),
              ),
              Container(
                height: 22,
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: AppColors.authBorder,
              ),
              Expanded(
                child: TextField(
                  focusNode: _focusNode,
                  controller: widget.controller,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: widget.onChanged,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authText,
                    letterSpacing: 0.4,
                  ),
                  decoration: const InputDecoration(
                    filled: false,
                    counterText: '',
                    hintText: '9876543210',
                    hintStyle: TextStyle(
                      fontSize: 14.5,
                      color: AppColors.mutedText,
                      fontWeight: FontWeight.w400,
                    ),
                    contentPadding: EdgeInsets.only(right: 14, top: 4, bottom: 10),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Interactive calendar picker field for Birth Date.
class DatePickerField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? errorText;
  final ValueChanged<String>? onDateSelected;

  const DatePickerField({
    super.key,
    required this.controller,
    this.label = 'Birth Date',
    this.errorText,
    this.onDateSelected,
  });

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  DateTime _parseInitial(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+'));
    if (parts.length == 3) {
      final d = int.tryParse(parts[0]);
      final mIdx = _months.indexWhere((m) => m.toLowerCase() == parts[1].toLowerCase());
      final y = int.tryParse(parts[2]);
      if (d != null && mIdx >= 0 && y != null) {
        return DateTime(y, mIdx + 1, d);
      }
    }
    return DateTime(1996, 8, 14);
  }

  String _formatDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    return '$dd ${_months[date.month - 1]} ${date.year}';
  }

  Future<void> _pick(BuildContext context) async {
    final initial = _parseInitial(controller.text);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1925),
      lastDate: DateTime.now(),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.authPrimary,
              onPrimary: Colors.white,
              surface: AppColors.authBackground,
              onSurface: AppColors.authText,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final formatted = _formatDate(picked);
      controller.text = formatted;
      onDateSelected?.call(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthInputShell(
      errorText: errorText,
      child: InkWell(
        borderRadius: BorderRadius.circular(AuthTokens.fieldRadius),
        onTap: () => _pick(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.authSecondaryText),
              const SizedBox(width: 8),
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, val, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.authSecondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        val.text.isEmpty ? 'Select Date' : val.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.authText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.authSecondaryText),
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive city selector field with searchable modal bottom sheet autocomplete.
class CitySearchField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? errorText;
  final ValueChanged<String>? onCitySelected;

  const CitySearchField({
    super.key,
    required this.controller,
    this.label = 'Birth City',
    this.errorText,
    this.onCitySelected,
  });

  static const List<String> _popularCities = [
    'Jaipur, Rajasthan',
    'New Delhi, Delhi',
    'Mumbai, Maharashtra',
    'Bengaluru, Karnataka',
    'Varanasi, Uttar Pradesh',
    'Ahmedabad, Gujarat',
    'Pune, Maharashtra',
    'Kolkata, West Bengal',
    'Hyderabad, Telangana',
    'Chennai, Tamil Nadu',
    'Lucknow, Uttar Pradesh',
    'Ujjain, Madhya Pradesh',
    'Haridwar, Uttarakhand',
    'Rishikesh, Uttarakhand',
    'Surat, Gujarat',
    'Indore, Madhya Pradesh',
    'Chandigarh, Punjab',
    'Patna, Bihar',
    'Kochi, Kerala',
    'Guwahati, Assam',
  ];

  Future<void> _openCityPicker(BuildContext context) async {
    final searchCtrl = TextEditingController();
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.authBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final query = searchCtrl.text.trim().toLowerCase();
            final matches = _popularCities
                .where((c) => query.isEmpty || c.toLowerCase().contains(query))
                .toList();

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SizedBox(
                height: 420,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.authBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Select Birth City',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.authText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Accurate birth city ensures precise Lagna and Panchang timings.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.authSecondaryText),
                    ),
                    const SizedBox(height: 12),
                    CustomTextInput(
                      controller: searchCtrl,
                      label: 'Search city or state',
                      prefixIcon: Icons.search_rounded,
                      onChanged: (_) => setModalState(() {}),
                    ),
                    const SizedBox(height: 12),
                    if (query.isNotEmpty && !matches.any((c) => c.toLowerCase() == query))
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.add_location_alt_outlined, color: AppColors.authPrimary),
                        title: Text(
                          'Use "${searchCtrl.text.trim()}"',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.authPrimary),
                        ),
                        onTap: () => Navigator.pop(ctx, searchCtrl.text.trim()),
                      ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: matches.length,
                        separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
                        itemBuilder: (_, idx) {
                          final city = matches[idx];
                          final isCurrent = city == controller.text;
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.location_on_outlined,
                              color: isCurrent ? AppColors.authPrimary : AppColors.authSecondaryText,
                              size: 20,
                            ),
                            title: Text(
                              city,
                              style: TextStyle(
                                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                                color: isCurrent ? AppColors.authPrimary : AppColors.authText,
                              ),
                            ),
                            trailing: isCurrent
                                ? const Icon(Icons.check_circle, color: AppColors.authPrimary, size: 18)
                                : null,
                            onTap: () => Navigator.pop(ctx, city),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    searchCtrl.dispose();
    if (selected != null && selected.isNotEmpty) {
      controller.text = selected;
      onCitySelected?.call(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthInputShell(
      errorText: errorText,
      child: InkWell(
        borderRadius: BorderRadius.circular(AuthTokens.fieldRadius),
        onTap: () => _openCityPicker(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 18, color: AppColors.authSecondaryText),
              const SizedBox(width: 8),
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, val, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.authSecondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        val.text.isEmpty ? 'Select City' : val.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.authText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.authSecondaryText),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three-option pill selector for Male / Female / Other.
class GenderSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const GenderSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const _options = [
    ('Male', Icons.male_rounded),
    ('Female', Icons.female_rounded),
    ('Other', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_options.length, (i) {
        final (label, icon) = _options[i];
        final selected = value == label;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < _options.length - 1 ? 10 : 0),
            child: GestureDetector(
              onTap: () => onChanged(label),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 44,
                decoration: BoxDecoration(
                  gradient: selected ? AuthTokens.orangeGradient : null,
                  color: selected ? null : AppColors.authWhite,
                  borderRadius: BorderRadius.circular(AuthTokens.chipRadius),
                  border: Border.all(
                    color: selected ? Colors.transparent : AppColors.authBorder,
                    width: 1.1,
                  ),
                  boxShadow: selected ? AuthTokens.buttonShadow : AuthTokens.cardShadow,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selected ? Icons.check_rounded : icon,
                          size: 16,
                          color: selected ? Colors.white : AppColors.authSecondaryText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : AppColors.authText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Primary orange gradient CTA button with loading state and subtle press scale.
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTap: enabled ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: AnimatedOpacity(
          opacity: enabled || widget.isLoading ? 1.0 : 0.6,
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              gradient: AuthTokens.orangeGradient,
              borderRadius: BorderRadius.circular(AuthTokens.buttonRadius),
              boxShadow: AuthTokens.buttonShadow,
            ),
            alignment: Alignment.center,
            child: widget.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.3),
                  )
                : Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Outlined pill button for OTP / Demo / Alternative authentication methods.
class SocialOrOtpButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  const SocialOrOtpButton({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(color: AppColors.authPrimary, strokeWidth: 2),
              )
            : Icon(icon, size: 19, color: AppColors.authPrimary),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.authText,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.authWhite,
          side: const BorderSide(color: Color(0xFFE7CFC0), width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthTokens.buttonRadius),
          ),
        ),
      ),
    );
  }
}

/// Checkbox with tappable Terms of Service and Privacy Policy rich links.
class CustomCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTermsTap;
  final VoidCallback onPrivacyTap;

  const CustomCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onTermsTap,
    required this.onPrivacyTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => onChanged(!value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              gradient: value ? AuthTokens.orangeGradient : null,
              color: value ? null : AppColors.authWhite,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: value ? Colors.transparent : AppColors.authBorder,
                width: 1.4,
              ),
            ),
            child: value
                ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: AppColors.authSecondaryText,
              ),
              children: [
                const TextSpan(text: 'I agree to the '),
                TextSpan(
                  text: 'Terms of Service',
                  style: const TextStyle(
                    color: AppColors.authPrimary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                  recognizer: TapGestureRecognizer()..onTap = onTermsTap,
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: const TextStyle(
                    color: AppColors.authPrimary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                  recognizer: TapGestureRecognizer()..onTap = onPrivacyTap,
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Top branding header supporting both Ivory (Register/Forgot) and Curved Orange (Login) styles.
class AuthenticationHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final String? title;
  final String? subtitle;
  final bool orangeHeader;
  final String? languageLabel;
  final VoidCallback? onLanguageTap;
  final bool showAstrologerBadge;

  const AuthenticationHeader({
    super.key,
    this.onBack,
    this.title,
    this.subtitle,
    this.orangeHeader = false,
    this.languageLabel,
    this.onLanguageTap,
    this.showAstrologerBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    if (orangeHeader) {
      return Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AuthTokens.loginHeaderGradient,
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(AuthTokens.headerBottomRadius),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AuthTokens.headerBottomRadius),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -54,
                top: 34,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.24,
                    child: Image.asset(
                      'assets/images/auth/02-zodiac-wheel.png',
                      width: 196,
                      height: 196,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              if (showAstrologerBadge)
                Positioned(
                  right: 18,
                  bottom: 14,
                  child: IgnorePointer(
                    child: Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.65),
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/auth/04-astrologer-portrait.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BackCircleButton(onTap: onBack),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/images/auth/01-swami-astro-brand-logo.png',
                                width: 52,
                                height: 46,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 2),
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Swami Astro',
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (languageLabel != null && onLanguageTap != null)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 118),
                            child: InkWell(
                              onTap: onLanguageTap,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.language_rounded, color: Colors.white, size: 14),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        languageLabel!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 14),
                                  ],
                                ),
                              ),
                            ),
                          )
                        else
                          const SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (title != null)
                      Padding(
                        padding: EdgeInsets.only(right: showAstrologerBadge ? 88 : 0),
                        child: Text(
                          title!,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                      ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: EdgeInsets.only(right: showAstrologerBadge ? 88 : 0),
                        child: Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.white.withValues(alpha: 0.9),
                            height: 1.35,
                          ),
                        ),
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

    // Ivory header variant (Create Your Account, Forgot Password?)
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: -62,
          top: -8,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.22,
              child: Image.asset(
                'assets/images/auth/02-zodiac-wheel.png',
                width: 176,
                height: 176,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
          child: Column(
            children: [
              Row(
                children: [
                  _BackCircleButton(onTap: onBack),
                  const Spacer(),
                  Image.asset(
                    'assets/images/auth/01-swami-astro-brand-logo.png',
                    width: 48,
                    height: 42,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                'Swami Astro',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF4B1E0D),
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 82,
                height: 2.5,
                decoration: BoxDecoration(
                  gradient: AuthTokens.orangeGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              if (title != null) ...[
                const SizedBox(height: 14),
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.authText,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: AppColors.authSecondaryText,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BackCircleButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _BackCircleButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.authWhite,
        shape: BoxShape.circle,
        boxShadow: AuthTokens.cardShadow,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.chevron_left_rounded, size: 24, color: AppColors.authText),
        onPressed: onTap ?? () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

/// Subtle temple & mountain decorative backdrop anchored cleanly to auth screen bottoms.
class AuthTempleFooter extends StatelessWidget {
  final double height;

  const AuthTempleFooter({super.key, this.height = 76});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.72,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Image.asset(
            'assets/images/auth/05-temple-mountain-footer.png',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }
}
