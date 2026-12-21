import 'package:flutter/material.dart';
import '../models/pedigree_model.dart';
import '../theme/app_theme.dart';
import 'pedigree_connectors.dart';

class PedigreeTreeWidget extends StatelessWidget {
  final PedigreeResponse pedigreeData;
  final String arah;
  final Function(int dombaId)? onNodeTap;

  const PedigreeTreeWidget({
    super.key,
    required this.pedigreeData,
    required this.arah,
    this.onNodeTap,
  });

  @override
  Widget build(BuildContext context) {
    return arah == 'leluhur'
        ? _buildAncestorTree(pedigreeData.root, pedigreeData.kedalaman)
        : _buildDescendantTree(pedigreeData.root);
  }

  // Vertical ancestor tree (mobile-friendly)
  Widget _buildAncestorTree(PedigreeNode node, int depth) {
    return Column(
      children: [
        // Generation 2 (Grandparents) - if depth >= 2
        if (depth >= 2 && (node.sire != null || node.dam != null))
          _buildGrandparentsRow(node),

        if (depth >= 2 && (node.sire != null || node.dam != null))
          const SizedBox(height: 12),

        // Connector from grandparents to parents
        if (depth >= 2 && (node.sire != null || node.dam != null))
          SizedBox(
            height: 30,
            child: CustomPaint(
              painter: GrandparentConnectorPainter(),
              size: const Size(double.infinity, 30),
            ),
          ),

        if (depth >= 2 && (node.sire != null || node.dam != null))
          const SizedBox(height: 12),

        // Generation 1 (Parents)
        if (node.sire != null || node.dam != null) _buildParentsRow(node),

        if (node.sire != null || node.dam != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 30,
            child: CustomPaint(
              painter: ParentConnectorPainter(),
              size: const Size(double.infinity, 30),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Generation 0 (Subject/Root)
        _buildPedigreeNodeCard(node, isRoot: true),
      ],
    );
  }

  Widget _buildGrandparentsRow(PedigreeNode node) {
    final sireNode = node.sire;
    final damNode = node.dam;

    return Row(
      children: [
        // Sire's parents (left side)
        Expanded(
          child: Column(
            children: [
              if (sireNode?.sire != null)
                _buildPedigreeNodeCard(
                  sireNode!.sire!,
                  label: '♂ Kakek Sire',
                  isCompact: true,
                )
              else
                _buildEmptyNode('Kakek Sire\ntidak diketahui'),
              const SizedBox(height: 6),
              if (sireNode?.dam != null)
                _buildPedigreeNodeCard(
                  sireNode!.dam!,
                  label: '♀ Nenek Sire',
                  isCompact: true,
                )
              else
                _buildEmptyNode('Nenek Sire\ntidak diketahui'),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Dam's parents (right side)
        Expanded(
          child: Column(
            children: [
              if (damNode?.sire != null)
                _buildPedigreeNodeCard(
                  damNode!.sire!,
                  label: '♂ Kakek Dam',
                  isCompact: true,
                )
              else
                _buildEmptyNode('Kakek Dam\ntidak diketahui'),
              const SizedBox(height: 6),
              if (damNode?.dam != null)
                _buildPedigreeNodeCard(
                  damNode!.dam!,
                  label: '♀ Nenek Dam',
                  isCompact: true,
                )
              else
                _buildEmptyNode('Nenek Dam\ntidak diketahui'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildParentsRow(PedigreeNode node) {
    return Row(
      children: [
        // Sire (Left)
        Expanded(
          child: node.sire != null
              ? _buildPedigreeNodeCard(node.sire!, label: '♂ Pejantan')
              : _buildEmptyNode('Pejantan\ntidak diketahui'),
        ),
        const SizedBox(width: 12),
        // Dam (Right)
        Expanded(
          child: node.dam != null
              ? _buildPedigreeNodeCard(node.dam!, label: '♀ Indukan')
              : _buildEmptyNode('Indukan\ntidak diketahui'),
        ),
      ],
    );
  }

  Widget _buildDescendantTree(PedigreeNode node) {
    return Column(
      children: [
        // Root domba
        _buildPedigreeNodeCard(node, isRoot: true),

        if (node.anak != null && node.anak!.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 30,
            child: CustomPaint(
              painter: ChildrenConnectorPainter(node.anak!.length),
              size: const Size(double.infinity, 30),
            ),
          ),
          const SizedBox(height: 12),

          // Children with expandable grandchildren
          _buildExpandableChildrenList(node.anak!),
        ],

        if (node.anak == null || node.anak!.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(
              'Belum ada keturunan tercatat',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textGrey.withValues(alpha: 0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildExpandableChildrenList(List<PedigreeNode> children) {
    return Column(
      children: children.map((child) => _ExpandableChildNode(
        child: child,
        onNodeTap: onNodeTap,
      )).toList(),
    );
  }

  Widget _buildPedigreeNodeCard(
    PedigreeNode node, {
    String? label,
    bool isRoot = false,
    bool isCompact = false,
  }) {
    final displayName = node.nama ?? node.tagId ?? 'ID #${node.id}';
    final statusColor = node.statusVerifikasi == 'terverifikasi'
        ? AppTheme.tagGreen
        : AppTheme.tagRed;
    final fontSize = isCompact ? 11.0 : (isRoot ? 14.0 : 12.0);
    final padding = isCompact ? 6.0 : 10.0;

    Widget cardContent = Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: isRoot ? AppTheme.primaryDark : const Color(0xFFE8F1E8),
        borderRadius: BorderRadius.circular(isRoot ? 12 : 8),
        border: node.terpotong
            ? Border.all(color: Colors.orange, width: 2)
            : null,
        boxShadow: isRoot
            ? [
                BoxShadow(
                  color: AppTheme.primaryDark.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            Text(
              label,
              style: TextStyle(
                fontSize: isCompact ? 9 : 10,
                color: isRoot ? Colors.white70 : AppTheme.textGrey,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isCompact ? 2 : 4),
          ],
          Text(
            displayName,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: isRoot ? Colors.white : AppTheme.textDark,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: isCompact ? 2 : 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                node.jenisKelamin == 'jantan' ? Icons.male : Icons.female,
                size: isCompact ? 10 : 12,
                color: isRoot ? Colors.white70 : AppTheme.textGrey,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  node.ras ?? 'Lokal',
                  style: TextStyle(
                    fontSize: isCompact ? 8 : 9,
                    color: isRoot ? Colors.white70 : AppTheme.textGrey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (!isCompact) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                node.kelengkapanLabel,
                style: TextStyle(
                  fontSize: 8,
                  color: node.statusVerifikasi == 'terverifikasi'
                      ? AppTheme.primaryDark
                      : Colors.red.shade900,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    // Wrap with InkWell if not root and onNodeTap is provided
    if (!isRoot && onNodeTap != null) {
      return InkWell(
        onTap: () => onNodeTap!(node.id),
        borderRadius: BorderRadius.circular(isRoot ? 12 : 8),
        child: cardContent,
      );
    }
    
    return cardContent;
  }

  Widget _buildEmptyNode(String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.textGrey,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// Expandable Child Node - Stateful for expand/collapse
class _ExpandableChildNode extends StatefulWidget {
  final PedigreeNode child;
  final Function(int dombaId)? onNodeTap;

  const _ExpandableChildNode({
    required this.child,
    this.onNodeTap,
  });

  @override
  State<_ExpandableChildNode> createState() => _ExpandableChildNodeState();
}

class _ExpandableChildNodeState extends State<_ExpandableChildNode> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hasGrandchildren = widget.child.anak != null && widget.child.anak!.isNotEmpty;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          // Child node with expand button
          GestureDetector(
            onTap: hasGrandchildren ? () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            } : null,
            child: Stack(
              children: [
                _buildChildCard(widget.child),
                if (hasGrandchildren)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryDark,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Grandchildren (expanded)
          if (_isExpanded && hasGrandchildren) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8, right: 8),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: AppTheme.primaryDark.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.subdirectory_arrow_right,
                        size: 16,
                        color: AppTheme.primaryDark.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Cucu (${widget.child.anak!.length})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildGrandchildrenGrid(widget.child.anak!),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChildCard(PedigreeNode node) {
    final displayName = node.nama ?? node.tagId ?? 'ID #${node.id}';
    final statusColor = node.statusVerifikasi == 'terverifikasi'
        ? AppTheme.tagGreen
        : AppTheme.tagRed;
    final hasChildren = node.anak != null && node.anak!.isNotEmpty;

    return InkWell(
      onTap: widget.onNodeTap != null ? () => widget.onNodeTap!(node.id) : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F1E8),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasChildren 
              ? AppTheme.primaryDark.withValues(alpha: 0.3)
              : const Color(0xFFE5EBE5),
            width: hasChildren ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Left: Icon & Basic Info
            Expanded(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      node.jenisKelamin == 'jantan' ? Icons.male : Icons.female,
                      size: 20,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          node.ras ?? 'Lokal',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            node.kelengkapanLabel,
                            style: TextStyle(
                              fontSize: 8,
                              color: node.statusVerifikasi == 'terverifikasi'
                                  ? AppTheme.primaryDark
                                  : Colors.red.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Right: Children count badge
            if (hasChildren)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryDark.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.child_care,
                      size: 14,
                      color: AppTheme.primaryDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${node.anak!.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrandchildrenGrid(List<PedigreeNode> grandchildren) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: grandchildren.map((grandchild) => 
        _buildGrandchildCard(grandchild)
      ).toList(),
    );
  }

  Widget _buildGrandchildCard(PedigreeNode node) {
    final displayName = node.nama ?? node.tagId ?? 'ID #${node.id}';
    
    return InkWell(
      onTap: widget.onNodeTap != null ? () => widget.onNodeTap!(node.id) : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: (MediaQuery.of(context).size.width - 96) / 2, // 2 columns with padding
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5EBE5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  node.jenisKelamin == 'jantan' ? Icons.male : Icons.female,
                  size: 14,
                  color: AppTheme.textGrey,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              node.ras ?? 'Lokal',
              style: const TextStyle(
                fontSize: 9,
                color: AppTheme.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
