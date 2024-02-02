This is on MacOS 10.15.7 Catalina.

```
xcode-select --install
sudo port install git
sudo port install ninja
sudo port install cmake
sudo port install boost
sudo port install libxml2
git clone https://skia.googlesource.com/skia.git
cd skia
git checkout chrome/m81
python2 tools/git-sync-deps
bin/gn gen out/Static --args='is_official_build=true is_component_build=false skia_use_system_libjpeg_turbo=false skia_use_system_libpng=false skia_use_system_libwebp=false skia_use_system_harfbuzz=false skia_use_system_icu=false skia_enable_skottie=false'
ninja -C out/Static
sudo mkdir /usr/local/lib
sudo cp out/Static/libskia.a /usr/local/lib
bin/gn gen out/Shared --args='is_official_build=true is_component_build=true skia_use_system_libjpeg_turbo=false skia_use_system_libpng=false skia_use_system_libwebp=false skia_use_system_harfbuzz=false skia_use_system_icu=false skia_enable_skottie=false'
ninja -C out/Shared
cd out/Shared
mv libskia.so libskia.dylib
install_name_tool -id "@rpath/libskia.dylib" libskia.dylib
sudo cp libskia.dylib /usr/local/lib
cd ../..
sudo mkdir /usr/local/include
ln -s "$(pwd)/skia/include" /usr/local/include/skia
sudo ln -s ./skia /usr/local/include/include
cd ..
git clone git@bitbucket.org:ccomjhc/chrt-master.git
cd chrt-master
mkdir build
cd build
cmake ..
make
```

The following patch has to be added on top of CHRT:

```patch
diff --git a/CMakeLists.txt b/CMakeLists.txt
index 85d7d56..cbf7757 100644
--- a/CMakeLists.txt
+++ b/CMakeLists.txt
@@ -56,6 +56,11 @@ if(NOT CMAKE_SIZEOF_VOID_P GREATER 0)
   message(FATAL_ERROR "Error in bitness of target platform. If you are crosscompiling, check your CMake toolchain file")
 endif()
 
+if (APPLE)
+    list(APPEND CMAKE_REQUIRED_INCLUDES /usr/local/include)
+    INCLUDE_DIRECTORIES("/usr/local/include")
+endif ()
+
 # Setup compiler
 include(cmake/UtilsStatus.cmake)
 include(cmake/UtilsDetectCXXCompiler.cmake )
diff --git a/src/SGEngine/lockable_socket.h b/src/SGEngine/lockable_socket.h
index 2c46c3e..4697d2b 100644
--- a/src/SGEngine/lockable_socket.h
+++ b/src/SGEngine/lockable_socket.h
@@ -245,7 +245,11 @@ namespace ccom {
 		boost::asio::io_service& get_io_service(void)
 		{
 			boost::mutex::scoped_lock lock(m_rxMutex);
-			return m_socket.get_io_service();
+#if BOOST_VERSION >= 107000
+                        return (boost::asio::io_context&)(m_socket).get_executor().context();
+#else
+                        return m_socket.get_io_service();
+#endif
 		}
 		
 	protected:
diff --git a/src/chrt/low_level_mmap.cpp b/src/chrt/low_level_mmap.cpp
index a376778..a3f4e24 100644
--- a/src/chrt/low_level_mmap.cpp
+++ b/src/chrt/low_level_mmap.cpp
@@ -229,7 +229,7 @@ MMapMapping::MMapMapping(MMapBackingFile *file, const u32 pages)
 	}
 #else
 	m_memory = mmap(NULL, m_length, PROT_READ | PROT_WRITE, MAP_FILE | MAP_SHARED, m_backing->SysReference(), 0);
-	if (m_memory < 0)
+	if (m_memory == MAP_FAILED)
 		throw ccom::chrt::ExMFCantMap();
 #endif
 }
@@ -288,7 +288,7 @@ void MMapMapping::Extend(const u32 pages)
 	m_hMapping = new_hMapping;
 #else
 	new_mem = mmap(NULL, extended_size, PROT_READ | PROT_WRITE, MAP_FILE | MAP_SHARED, m_backing->SysReference(), 0);
-	if (new_mem < 0)
+	if (new_mem == MAP_FAILED)
 		throw ccom::chrt::ExMFCantMap();
 	munmap(m_memory, m_length);
 #endif
diff --git a/src/slogcxx/VERSION b/src/slogcxx/VERSION
deleted file mode 100644
index 5a2a580..0000000
--- a/src/slogcxx/VERSION
+++ /dev/null
@@ -1 +0,0 @@
-0.6
```


Outdated docs:

 - https://bitbucket.org/ccomjhc/chrt-master/wiki/compile-skia.md