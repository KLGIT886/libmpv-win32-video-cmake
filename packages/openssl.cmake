ExternalProject_Add(openssl
    DEPENDS
        zlib
        zstd
        brotli
    GIT_REPOSITORY https://github.com/openssl/openssl.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--sparse --filter=tree:0"
    GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !test"
    # OpenSSL 2026-11-24 的 cf792927（param-names）把 OSSL_PKEY_PARAM_* 从 #define
    # 改成了导出变量（util/libcrypto.num + mkdef 生成的 .def），aarch64 静态链接
    # 叠加 ThinLTO 时，ld.lld 无法对 IMAGE_REL_ARM64_PAGEBASE_REL21 做数据自动导入，
    # 报 "unable to automatically import from OSSL_PKEY_PARAM_*"，ffmpeg configure
    # 里 libssh 的测试链接因此失败（x86/i686 不受影响）。
    # 暂钉在引入该改动的前一个提交（即上游 11-23 成功构建时的状态），等上游修复后再解除。
    GIT_REMOTE_NAME origin
    GIT_RESET ce0aecb64e704e8783d8d428b3302a402e153525
    GIT_SUBMODULES ""
    UPDATE_COMMAND ""
    PATCH_COMMAND ${EXEC} git am --3way ${CMAKE_CURRENT_SOURCE_DIR}/openssl-*.patch
    CONFIGURE_COMMAND ${EXEC} mkdir -p apps/include
    COMMAND ${EXEC} CONF=1 <SOURCE_DIR>/Configure
        --cross-compile-prefix=${TARGET_ARCH}-
        --prefix=${MINGW_INSTALL_PREFIX}
        --libdir=lib
        --release
        no-autoload-config
        ${openssl_target}
        ${openssl_ec_opt}
        no-ssl3-method
        enable-brotli
        no-whirlpool
        no-filenames
        no-camellia
        enable-zstd
        no-capieng
        no-shared
        no-rmd160
        no-module
        no-legacy
        no-tests
        threads
        no-docs
        no-apps
        no-ocsp
        no-ssl3
        no-cmac
        no-mdc2
        no-idea
        no-cast
        no-seed
        no-aria
        no-err
        no-dso
        no-dsa
        no-srp
        no-rc2
        no-rc4
        no-sm2
        no-sm3
        no-sm4
        no-md4
        no-cms
        no-cmp
        no-dh
        no-bf
        zlib
    BUILD_COMMAND ${MAKE} build_sw
    INSTALL_COMMAND ${MAKE} install_sw
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(openssl)
cleanup(openssl install)
