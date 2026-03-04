load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")

def define_modules(target, variant):
    kernel_build_variant = "{}_{}".format(target, variant)
    include_base = "../../../{}".format(native.package_name())

    #The below will take care of the defconfig
    #include_defconfig = ":{}_defconfig".format(variant)
    deps_core = select({
	"//build/qcom_build_extensions:qtisocrepo_true": [
		"//soc-repo:all_headers",
		"//soc-repo:{}/drivers/soc/qcom/qmi_helpers".format(kernel_build_variant),
	],
	"//build/qcom_build_extensions:qtisocrepo_false": [
		"//msm-kernel:all_headers",
	],
    })

    deps_ctl = select({
	"//build/qcom_build_extensions:qtisocrepo_true": [
		"//soc-repo:all_headers",
		"//soc-repo:{}/drivers/soc/qcom/qmi_helpers".format(kernel_build_variant),
		"//soc-repo:{}/kernel/trace/qcom_ipc_logging".format(kernel_build_variant),
	],
	"//build/qcom_build_extensions:qtisocrepo_false": [
		"//msm-kernel:all_headers",
	],
    })

    kernel_build = select({
	"//build/qcom_build_extensions:qtisocrepo_true": "//soc-repo:{}_base_kernel".format(kernel_build_variant),
	"//build/qcom_build_extensions:qtisocrepo_false": "//msm-kernel:{}".format(kernel_build_variant),
    })

    ddk_module(
        name = "{}_rmnet_ctl".format(kernel_build_variant),
        out = "rmnet_ctl.ko",
        srcs = [
            "core/rmnet_ctl_ipa.c",
            "core/rmnet_ctl.h",
            "core/rmnet_ctl_client.h",
        ],
        kconfig = "core/Kconfig",
        conditional_srcs = {
            "CONFIG_ARCH_SUN": {
                True: [
                    "core/rmnet_ctl_client.c",
                ],
            },
            "CONFIG_ARCH_CANOE": {
                True: [
                    "core/rmnet_ctl_client.c",
                ],
            },
            "CONFIG_ARCH_VIENNA": {
                True: [
                    "core/rmnet_ctl_client.c",
                ],
            },
            "CONFIG_ARCH_YUPIK": {
                True: [
                    "core/rmnet_ctl_client.c",
                ],
            },
            "CONFIG_ARCH_ART": {
                True: [
                    "core/rmnet_ctl_client.c",
                ],
            },
        },
        kernel_build = kernel_build,
        deps = deps_ctl + [
            "//vendor/qcom/opensource/dataipa:{}_ipam".format(kernel_build_variant),
            "//vendor/qcom/opensource/dataipa:include_headers",
        ],
    )


    ddk_module(
        name = "{}_rmnet_core".format(kernel_build_variant),
        out = "rmnet_core.ko",
        srcs = [
            "core/rmnet_config.c",
            "core/rmnet_descriptor.c",
            "core/rmnet_genl.c",
            "core/rmnet_handlers.c",
            "core/rmnet_map_command.c",
            "core/rmnet_map_data.c",
            "core/rmnet_module.c",
            "core/rmnet_vnd.c",
            "core/dfc_qmap.c",
            "core/dfc_qmi.c",
            "core/qmi_rmnet.c",
            "core/wda_qmi.c",
            "core/rmnet_ll.c",
            "core/rmnet_ll_ipa.c",
            "core/rmnet_qmap.c",
            "core/rmnet_ll_qmap.c",
        ],
        local_defines = [
            "RMNET_TRACE_INCLUDE_PATH={}/core".format(include_base),
        ],
        kernel_build = kernel_build,
        deps = deps_core + [
            ":rmnet_core_headers",
            ":{}_rmnet_ctl".format(kernel_build_variant),
            "//vendor/qcom/opensource/dataipa:{}_ipam".format(kernel_build_variant),
            "//vendor/qcom/opensource/datarmnet-ext/mem:{}_rmnet_mem".format(kernel_build_variant),
            "//vendor/qcom/opensource/dataipa:include_headers",
            "//vendor/qcom/opensource/datarmnet-ext/mem:rmnet_mem_headers",
        ],
    )

    pkg_files(
        name = kernel_build_variant + "_dist_files",
        srcs = [
            "{}_rmnet_core".format(kernel_build_variant),
            "{}_rmnet_ctl".format(kernel_build_variant),
        ],
        visibility = ["//visibility:private"],
        strip_prefix = strip_prefix.files_only(),
    )

    pkg_install(
        name = "{}_datarmnet_modules_dist".format(kernel_build_variant),
        srcs = [":{}_dist_files".format(kernel_build_variant)],
        destdir = "out/target/product/{}/dlkm/lib/modules/".format(target),
    )
