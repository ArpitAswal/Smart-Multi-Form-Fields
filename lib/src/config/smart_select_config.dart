part of 'smart_field_config.dart';

/// Holds a typed selection independently from the text used to search for it.
/// Applications own and dispose a controller they provide to [SmartSelectConfig].
class SmartSelectController<T extends Object> extends ValueNotifier<T?> {
  /// Creates a controller with an optional initial selection.
  SmartSelectController([super.value]);
}

/// Selects one item from local options, remote suggestions, or recent items.
///
/// [itemId] supplies the stable form value. [itemLabel] supplies visible text.
/// Keeping these distinct lets an application submit a product ID while showing
/// the product name. IDs must be unique across options and recent items.
final class SmartSelectConfig<T extends Object> extends SmartFieldConfig {
  /// Creates a single-selection field.
  SmartSelectConfig({
    required this.itemId,
    required this.itemLabel,
    this.items = const [],
    this.recentItems = const [],
    this.search,
    this.searchable = true,
    this.minQueryLength = 1,
    this.debounce = const Duration(milliseconds: 300),
    this.isCaseSensitive = false,
    this.isItemEnabled,
    this.itemBuilder,
    this.initialSelection,
    this.selectionController,
    this.selectionValidator,
    this.onSelected,
    this.showClearButton = true,
    this.menuSpacing = 4,
    super.label,
    super.hint,
    super.helperText,
    super.isRequired = false,
    super.enabled = true,
    super.labelStyle,
    super.inputStyle,
    super.hintStyle,
    super.helperStyle,
    super.errorStyle,
    super.focusNode,
    super.validateMode,
  }) : assert(minQueryLength >= 0),
       assert(menuSpacing >= 0 && menuSpacing < double.infinity),
       assert(!debounce.isNegative),
       super(
         validators: const [],
         autoTrim: false,
         controller: null,
         nextFocusNode: null,
         textInputAction: null,
         onChanged: null,
         onSubmitted: null,
       );

  /// Choices kept in memory, such as countries or departments.
  /// Shown when the menu opens and filtered by label while typing. Matching
  /// local items precede remote results. Rebuilding with a new list updates it.
  final List<T> items;

  /// Previously selected items supplied by the application.
  /// Shown before [items] when the menu is open and the query is empty. The package does not
  /// save this list, and duplicate [itemId] values appear only once.
  final List<T> recentItems;

  /// Loads suggestions for the current query, for example from a product API.
  /// The field waits for [debounce] and ignores responses to older queries.
  /// Results are merged with matching [items]. For duplicate IDs the local
  /// item wins. Leave [items] empty to use only remote search results.
  /// Throwing shows an error with a retry action. The app owns the API call.
  final Future<List<T>> Function(String query)? search;

  /// Whether users can type to filter [items] or request [search] results.
  /// When false, the field is a choice-only list with a read-only text box.
  final bool searchable;

  /// Minimum query length before calling [search]. Local filtering still runs.
  final int minQueryLength;

  /// Delay after typing before calling [search]. Defaults to 300 milliseconds.
  final Duration debounce;

  /// Converts an item to the stable string returned by the field's `value`.
  /// For a country, this could return `IN` while [itemLabel] shows `India`.
  /// For a product model, return its database ID. IDs must be unique across
  /// [items], [recentItems], and [search] results so duplicates can be removed.
  /// This callback is required even for strings because display text can change.
  final String Function(T item) itemId;

  /// Converts an item to the text shown in the field after selection.
  /// For example, a product can display its name while [itemId] returns its ID.
  final String Function(T item) itemLabel;

  /// Whether filtering and exact label matching distinguish letter case.
  /// Defaults to false, so `india` matches `India`. When true, only `India`
  /// matches the complete label. Matching uses [itemLabel], not [itemId].
  final bool isCaseSensitive;

  /// Return false for an option the user may see but cannot choose.
  /// Useful for an unavailable shipping method or an out-of-stock product.
  /// Use [enabled] to disable the entire field instead.
  /// Validation also checks supplied selections against the available item.
  final bool Function(T item)? isItemEnabled;

  /// Optionally renders a suggestion row for any item type, such as a country
  /// flag and name or a product name and category. Defaults to [itemLabel].
  /// The field still handles tapping and selection around the returned widget.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// Item displayed when the field first appears, unless [selectionController]
  /// already has a selection. Changing this later does not reset user input.
  /// Its ID must exist in [items], [recentItems], or loaded search results and
  /// the matching item must be enabled for validation to succeed.
  final T? initialSelection;

  /// Allows the app to read or change the selected item programmatically.
  /// The caller owns this controller and must dispose it with its screen.
  /// Supplied values follow the same availability checks as [initialSelection].
  final SmartSelectController<T>? selectionController;

  /// Checks a chosen item after the built-in required check.
  /// Return an error message to reject it, or null to accept it. This is
  /// useful for rules such as a delivery region that depends on the order.
  /// A complete, unique label match counts as a selection even when typed.
  /// Unknown, partial, ambiguous, and disabled labels fail built-in selection
  /// validation without requiring this callback.
  final FormFieldValidator<T>? selectionValidator;

  /// Reports the selected item, or null when it is cleared.
  final ValueChanged<T?>? onSelected;

  /// Shows a clear action when the field contains text or a selection.
  final bool showClearButton;

  /// Space in logical pixels between the field and its options panel.
  /// Defaults to 4. The panel follows the field's width on every screen.
  final double menuSpacing;

  /// Builds the field while retaining T across the non-generic dispatcher.
  Widget buildField(Key? key) =>
      SmartSelectFieldImpl<T>(key: key, config: this);

  @override
  SmartFieldType get type => SmartFieldType.select;
}
