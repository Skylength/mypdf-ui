import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MaterialApp(
    home: UploadPage(),
    debugShowCheckedModeBanner: false,
  ));
}

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  bool _isSaving = false;
  String? _savedPath;
  String? _fileName;

  Future<void> _pickAndSavePdf() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: false,
      );
      if (result == null || result.files.isEmpty) {
        return;
      }

      final picked = result.files.first;
      if (kIsWeb) {
        final bytes = picked.bytes;
        if (bytes == null) {
          _showSnack('未获取到文件数据');
          return;
        }
        if (!mounted) return;
        setState(() {
          _savedPath = '浏览器内存（未写入磁盘）';
          _fileName = picked.name.isNotEmpty ? picked.name : 'PDF';
        });
        _showSnack('Web 暂不支持写入本地，仅缓存内存');
        return;
      }

      if (picked.path == null) {
        _showSnack('未获取到文件路径');
        return;
      }

      final sourceFile = File(picked.path!);
      if (!await sourceFile.exists()) {
        _showSnack('未找到文件');
        return;
      }

      final baseDir = await getApplicationSupportDirectory();
      final saveRoot = Platform.isWindows
          ? Directory('${baseDir.parent.path}/mypdf-cilent')
          : baseDir;
      final saveDir = Directory('${saveRoot.path}/convert');
      if (!await saveDir.exists()) {
        await saveDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeName = picked.name.isNotEmpty ? picked.name : 'document.pdf';
      final sanitizedName = safeName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final target = File('${saveDir.path}/pdf_${timestamp}_$sanitizedName');

      final saved = await sourceFile.copy(target.path);

      if (!mounted) return;
      setState(() {
        _savedPath = saved.path;
        _fileName = picked.name.isNotEmpty ? picked.name : 'PDF';
      });
      _showSnack('PDF 已保存');
    } catch (e) {
      _showSnack('保存失败：$e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Text(
                '上传 PDF',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 48),
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: _isSaving ? null : _pickAndSavePdf,
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(
                        maxWidth: 520,
                        maxHeight: 320,
                      ),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blueAccent, width: 1.4),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x11000000),
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_upload_outlined,
                            size: 64,
                            color: Colors.blueAccent,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isSaving ? '正在保存 PDF...' : '拖拽 PDF 到此区域\n或点击选择文件',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.4,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_savedPath != null)
                            Column(
                              children: [
                                Text(
                                  '已保存：${_fileName ?? 'PDF'}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _savedPath!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0x99000000),
                                  ),
                                ),
                              ],
                            )
                          else
                            const Text(
                              '选择后自动保存到应用目录 /convert',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0x99000000),
                              ),
                            ),
                          if (_isSaving) ...[
                            const SizedBox(height: 16),
                            const SizedBox(
                              width: 32,
                              height: 32,
                              child: CircularProgressIndicator(strokeWidth: 2.8),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _pickAndSavePdf,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    '点击转换',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
