resource "kubernetes_namespace_v1" "argocd" {
  metadata {
    name = var.namespace
  }
}

resource "helm_release" "argocd" {
  name       = var.release_name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.chart_version
  namespace  = kubernetes_namespace_v1.argocd.metadata[0].name

  values = [
    file("${path.module}/values.yaml")
  ]

  wait    = true
  timeout = 900
  atomic  = true
}

resource "helm_release" "applications" {
  name      = "argocd-applications"
  chart     = "${path.module}/charts"
  namespace = kubernetes_namespace_v1.argocd.metadata[0].name

  values = [
    yamlencode({
      repository = {
        url = var.gitops_repo_url
      }

      application = {
        name           = var.application_name
        targetRevision = var.gitops_target_revision
        path           = var.gitops_chart_path

        destination = {
          namespace = var.application_namespace
        }
      }
    })
  ]

  wait    = true
  timeout = 300
  atomic  = true

  depends_on = [helm_release.argocd]
}
