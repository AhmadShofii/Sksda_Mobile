content = open('lib/features/auth/services/auth_service.dart', encoding='utf-8').read()
fixed = content.replace("import '../../core/", "import '../../../core/")
with open('lib/features/auth/services/auth_service.dart', 'w', encoding='utf-8') as f:
    f.write(fixed)
print('Fixed', fixed[:200])
