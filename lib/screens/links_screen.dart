import 'package:flutter/material.dart';
import '../models/short_link.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class LinksScreen extends StatefulWidget {
  const LinksScreen({super.key, required this.state});
  final AppState state;

  @override
  State<LinksScreen> createState() => _LinksScreenState();
}

class _LinksScreenState extends State<LinksScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';
  String _sort = 'Newest';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ShortLink> _filteredLinks() {
    final query = _searchController.text.trim().toLowerCase();
    var list = widget.state.links.where((link) {
      if (_filter == 'Active' && !link.isActive) return false;
      if (_filter == 'Expired' && link.isActive) return false;
      if (query.isNotEmpty) {
        return link.title.toLowerCase().contains(query) ||
            link.slug.toLowerCase().contains(query) ||
            link.destinationUrl.toLowerCase().contains(query) ||
            link.urlType.toLowerCase().contains(query) ||
            (link.liveShortUrl?.toLowerCase().contains(query) ?? false);
      }
      return true;
    }).toList();

    if (_sort == 'Most Clicks') {
      list.sort((a, b) => b.clicks.compareTo(a.clicks));
    } else if (_sort == 'Oldest') {
      list = list.reversed.toList();
    }
    return list;
  }

  void _confirmDelete(ShortLink link) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Link?'),
        content: Text('Are you sure you want to delete "${link.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.state.deleteLink(link.id);
              showShortifyToast(context, 'Deleted ${link.shortUrl}');
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.expiredText),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final p = AppPalette.of(context);
    final items = _filteredLinks();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShortifyAppHeader(state: state, useFullLogo: true),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        state.t('My Links', 'আমার লিংকসমূহ'),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${state.totalLinksCount} ${state.t('total', 'মোট')}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Search + Sort row
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: p.border),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 11),
                              Icon(
                                Icons.search_rounded,
                                size: 19,
                                color: p.textSecondary,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (_) => setState(() {}),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: p.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    hintText: state.t(
                                      'Search title or slug...',
                                      'শিরোনাম বা স্লাগ খুঁজুন...',
                                    ),
                                    hintStyle: TextStyle(
                                      fontSize: 13,
                                      color: p.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: p.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _sort,
                            dropdownColor: p.surface,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: p.textPrimary,
                            ),
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                            onChanged: (v) {
                              if (v != null) setState(() => _sort = v);
                            },
                            items: const [
                              DropdownMenuItem(
                                value: 'Newest',
                                child: Text('Newest'),
                              ),
                              DropdownMenuItem(
                                value: 'Most Clicks',
                                child: Text('Most Clicks'),
                              ),
                              DropdownMenuItem(
                                value: 'Oldest',
                                child: Text('Oldest'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Filter chips
                  Row(
                    children: [
                      for (final label in ['All', 'Active', 'Expired']) ...[
                        _FilterChipPill(
                          label: label,
                          selected: _filter == label,
                          onTap: () => setState(() => _filter = label),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (items.isEmpty)
                    AppCard(
                      padding: const EdgeInsets.all(28),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.link_off_rounded,
                              size: 36,
                              color: p.textMuted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.links.isEmpty
                                  ? 'No shortened links yet'
                                  : 'No links match your filter',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    for (int i = 0; i < items.length; i++) ...[
                      LinkCard(
                        link: items[i],
                        showDateAndActions: true,
                        onTap: () => state.openLinkDetails(items[i]),
                        onDelete: () => _confirmDelete(items[i]),
                      ),
                      if (i != items.length - 1) const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : p.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : p.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : p.textPrimary,
          ),
        ),
      ),
    );
  }
}
