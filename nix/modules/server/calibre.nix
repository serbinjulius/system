{ ... }:
{
  virtualisation.oci-containers.containers.calibre = {
    image = "crocodilestick/calibre-web-automated:latest";
    ports = [ "8083:8083" ];
    volumes = [
      "/data/system/state/calibrewebautomated:/config"
      "/data/library/media/ebook/ingest:/cwa-book-ingest"
      "/data/library/media/ebook/library:/calibre-library"
      ];
    environment = {
      PUID = "1000";
      PGID = "1000";
      TZ = "Asia/Kolkata";
    };
  };

  systemd.services.docker-calibre.unitConfig.RequiresMountFor = "/data";
}